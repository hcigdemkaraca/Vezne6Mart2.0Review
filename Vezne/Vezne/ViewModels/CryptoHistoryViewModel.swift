//
//  CryptoHistoryViewModel.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation
import Observation

// MARK: - ViewModel

/// Drives the crypto historical chart.
///
/// Fetches USD-denominated prices for both the base and target crypto,
/// then computes the cross-rate (base/target) for each data point.
@Observable
final class CryptoHistoryViewModel {

    // MARK: - State

    var baseCrypto: CryptoCurrency = CryptoData.all.first { $0.symbol == "AVAX" }
        ?? CryptoData.defaultBase

    var targetCrypto: CryptoCurrency = CryptoData.all.first { $0.symbol == "BTC" }
        ?? CryptoData.all[1]

    var selectedPeriod: TimePeriod = .threeMonths

    var dataPoints: [RateDataPoint] = []

    var isLoading: Bool = false
    var errorMessage: String?

    var showBasePicker: Bool = false
    var showTargetPicker: Bool = false

    // MARK: - Private

    private let cryptoService: CryptoServiceProtocol

    // MARK: - Init

    init(cryptoService: CryptoServiceProtocol = CryptoService()) {
        self.cryptoService = cryptoService
    }

    // MARK: - Computed

    /// Trigger used with `.task(id:)` to auto-reload when inputs change.
    var taskTrigger: String {
        "\(baseCrypto.coinGeckoId)-\(targetCrypto.coinGeckoId)-\(selectedPeriod.rawValue)"
    }

    var hasData: Bool { dataPoints.count >= 2 }

    var lowRate: Double?  { dataPoints.map(\.rate).min() }
    var highRate: Double? { dataPoints.map(\.rate).max() }

    var change: Double? {
        guard let first = dataPoints.first?.rate,
              let last  = dataPoints.last?.rate
        else { return nil }
        return last - first
    }

    var changePercent: Double? {
        guard let first = dataPoints.first?.rate, first != 0,
              let delta = change
        else { return nil }
        return (delta / first) * 100
    }

    var isPositiveChange: Bool { (change ?? 0) >= 0 }

    // MARK: - Networking

    /// Loads historical cross-rate data for baseCrypto → targetCrypto.
    func loadHistory() async {
        isLoading = true
        errorMessage = nil

        do {
            // Small debounce: if the user is rapidly switching cryptos, wait briefly
            // so we don't fire many requests that will all get rate-limited.
            try await Task.sleep(nanoseconds: 300_000_000) // 0.3s
            try Task.checkCancellation()

            // Fetch USD price history sequentially to avoid CoinGecko rate-limiting.
            let basePrices = try await cryptoService.fetchHistoricalPrices(
                coinId: baseCrypto.coinGeckoId, days: selectedPeriod.days
            )

            try Task.checkCancellation()

            // Pause between the two requests to reduce rate-limit pressure.
            try await Task.sleep(nanoseconds: 1_500_000_000) // 1.5s
            try Task.checkCancellation()

            let targetPrices = try await cryptoService.fetchHistoricalPrices(
                coinId: targetCrypto.coinGeckoId, days: selectedPeriod.days
            )

            try Task.checkCancellation()

            // Build a lookup for target prices keyed by date rounded to the start of the hour.
            let calendar = Calendar.current
            var targetLookup: [Date: Double] = [:]
            for item in targetPrices {
                let rounded = Self.roundToHour(item.date, calendar: calendar)
                targetLookup[rounded] = item.price
            }

            // Compute cross-rate for each base data point.
            var points: [RateDataPoint] = []
            for item in basePrices {
                let rounded = Self.roundToHour(item.date, calendar: calendar)

                guard let targetPrice = targetLookup[rounded], targetPrice > 0 else { continue }
                let rate = item.price / targetPrice
                points.append(RateDataPoint(date: item.date, rate: rate))
            }

            self.dataPoints = points.sorted { $0.date < $1.date }

            if self.dataPoints.isEmpty {
                self.errorMessage = "Seçilen dönem için veri bulunamadı."
            }
        } catch is CancellationError {
            // Task was cancelled because the user changed selection — this is normal.
            return
        } catch {
            self.errorMessage = "API istek limiti aşıldı. Lütfen birkaç saniye bekleyip tekrar deneyin."
            self.dataPoints = []
        }

        isLoading = false
    }

    /// Rounds a date to the start of its hour (minute=0, second=0).
    /// Ensures timestamps from two separate API calls match correctly.
    private static func roundToHour(_ date: Date, calendar: Calendar) -> Date {
        let comps = calendar.dateComponents([.year, .month, .day, .hour], from: date)
        return calendar.date(from: comps) ?? date
    }

    // MARK: - Actions

    func selectBaseCrypto(_ crypto: CryptoCurrency) {
        baseCrypto = crypto
        showBasePicker = false
        HapticManager.selectionChanged()
    }

    func selectTargetCrypto(_ crypto: CryptoCurrency) {
        targetCrypto = crypto
        showTargetPicker = false
        HapticManager.selectionChanged()
    }

    func swapCryptos() {
        let temp = baseCrypto
        baseCrypto = targetCrypto
        targetCrypto = temp
        HapticManager.mediumImpact()
    }

    // MARK: - Formatting

    func formatRate(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        if value >= 1 {
            formatter.minimumFractionDigits = 4
            formatter.maximumFractionDigits = 4
        } else if value >= 0.001 {
            formatter.minimumFractionDigits = 6
            formatter.maximumFractionDigits = 6
        } else {
            formatter.minimumFractionDigits = 8
            formatter.maximumFractionDigits = 8
        }
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    var changeDisplayText: String {
        guard let delta = change, let pct = changePercent else { return "–" }
        let sign = delta >= 0 ? "+" : ""
        return "\(sign)\(formatRate(delta)) (\(sign)\(String(format: "%.1f", pct))%)"
    }
}
