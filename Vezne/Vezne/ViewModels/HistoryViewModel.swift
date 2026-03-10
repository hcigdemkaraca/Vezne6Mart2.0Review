//
//  HistoryViewModel.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation
import Observation

// MARK: - ViewModel

/// Drives the historical exchange rate chart screen.
@Observable
final class HistoryViewModel {

    // MARK: - State

    /// Base currency for the chart (left side).
    var baseCurrency: Currency = CurrencyData.defaultBase

    /// Target currency for the chart (right side).
    var targetCurrency: Currency = CurrencyData.defaultTarget

    /// Currently selected time range.
    var selectedPeriod: TimePeriod = .threeMonths

    /// Data points fed into the chart.
    var dataPoints: [RateDataPoint] = []

    /// Network activity indicator.
    var isLoading: Bool = false

    /// Error message shown on failure.
    var errorMessage: String?

    /// Sheet controls.
    var showBasePicker: Bool = false
    var showTargetPicker: Bool = false

    // MARK: - Private

    private let currencyService: CurrencyServiceProtocol

    // MARK: - Init

    init(currencyService: CurrencyServiceProtocol = CurrencyService()) {
        self.currencyService = currencyService
    }

    // MARK: - Computed (Stats)

    /// A unique key that changes whenever a re-fetch is needed.
    /// Used with `.task(id:)` to auto-reload.
    var taskTrigger: String {
        "\(baseCurrency.code)-\(targetCurrency.code)-\(selectedPeriod.rawValue)"
    }

    /// `true` when at least two data points are available.
    var hasData: Bool { dataPoints.count >= 2 }

    /// Lowest rate in the current period.
    var lowRate: Double? { dataPoints.map(\.rate).min() }

    /// Highest rate in the current period.
    var highRate: Double? { dataPoints.map(\.rate).max() }

    /// Absolute change: last rate − first rate.
    var change: Double? {
        guard let first = dataPoints.first?.rate,
              let last  = dataPoints.last?.rate
        else { return nil }
        return last - first
    }

    /// Percentage change over the period.
    var changePercent: Double? {
        guard let first = dataPoints.first?.rate, first != 0,
              let delta = change
        else { return nil }
        return (delta / first) * 100
    }

    /// `true` when the change is non-negative.
    var isPositiveChange: Bool {
        (change ?? 0) >= 0
    }

    // MARK: - Networking

    /// Loads historical rates for the current base → target pair and period.
    func loadHistoricalRates() async {
        isLoading = true
        errorMessage = nil

        do {
            let points = try await currencyService.fetchHistoricalRates(
                base: baseCurrency.code,
                target: targetCurrency.code,
                from: selectedPeriod.startDate,
                to: .now
            )
            self.dataPoints = points
        } catch {
            self.errorMessage = "Geçmiş veriler yüklenemedi. Lütfen tekrar deneyin."
            self.dataPoints = []
        }

        isLoading = false
    }

    // MARK: - Actions

    func selectBaseCurrency(_ currency: Currency) {
        baseCurrency = currency
        showBasePicker = false
        HapticManager.selectionChanged()
    }

    func selectTargetCurrency(_ currency: Currency) {
        targetCurrency = currency
        showTargetPicker = false
        HapticManager.selectionChanged()
    }

    func swapCurrencies() {
        let temp = baseCurrency
        baseCurrency = targetCurrency
        targetCurrency = temp
        HapticManager.mediumImpact()
    }

    // MARK: - Formatting

    /// Formats a rate value for display (e.g., in stats section).
    func formatRate(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 4
        formatter.maximumFractionDigits = 4
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.4f", value)
    }

    /// Formats the change with sign and percentage.
    var changeDisplayText: String {
        guard let delta = change, let pct = changePercent else { return "–" }
        let sign = delta >= 0 ? "+" : ""
        return "\(sign)\(formatRate(delta)) (\(sign)\(String(format: "%.1f", pct))%)"
    }
}
