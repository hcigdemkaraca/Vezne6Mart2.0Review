//
//  CurrencyTrendViewModel.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import Foundation
import Observation

@Observable
final class CurrencyTrendViewModel {

    enum Granularity: String, CaseIterable, Identifiable {
        case monthly = "Aylık"
        case yearly = "Yıllık"
        var id: String { rawValue }
    }

    var selectedCurrency: Currency = CurrencyData.defaultBase
    var granularity: Granularity = .monthly

    var dataPoints: [RateDataPoint] = []
    var isLoading: Bool = false
    var errorMessage: String?

    var showCurrencyPicker: Bool = false

    private let service: CurrencyServiceProtocol

    init(service: CurrencyServiceProtocol = CurrencyService()) {
        self.service = service
    }

    var taskTrigger: String {
        "\(selectedCurrency.code)-\(granularity.rawValue)"
    }

    var hasData: Bool { dataPoints.count >= 2 }

    func syncCurrencyIfNeeded(_ currency: Currency) {
        if selectedCurrency.code != currency.code {
            selectedCurrency = currency
        }
    }

    func selectCurrency(_ currency: Currency) {
        selectedCurrency = currency
        showCurrencyPicker = false
        HapticManager.selectionChanged()
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let startDate: Date = {
                switch granularity {
                case .monthly:
                    return Calendar.current.date(byAdding: .month, value: -12, to: .now) ?? .now
                case .yearly:
                    return Calendar.current.date(byAdding: .year, value: -10, to: .now) ?? .now
                }
            }()

            let rawPoints = try await service.fetchHistoricalRates(
                base: selectedCurrency.code,
                target: "TRY",
                from: startDate,
                to: .now
            )
            dataPoints = aggregate(rawPoints, by: granularity)
        } catch {
            dataPoints = []
            errorMessage = "Trend verileri yüklenemedi. Lütfen tekrar deneyin."
        }
    }

    func formatRate(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.4f", value)
    }

    func formatTRY(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.numberStyle = .currency
        formatter.currencyCode = "TRY"
        formatter.currencySymbol = "₺"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        return formatter.string(from: NSNumber(value: value)) ?? "₺\(formatRate(value))"
    }

    private func aggregate(_ points: [RateDataPoint], by granularity: Granularity) -> [RateDataPoint] {
        guard !points.isEmpty else { return [] }

        let calendar = Calendar(identifier: .gregorian)
        let grouped: [DateComponents: [RateDataPoint]] = Dictionary(grouping: points) { point in
            let comps = calendar.dateComponents([.year, .month], from: point.date)
            switch granularity {
            case .monthly:
                return DateComponents(year: comps.year, month: comps.month)
            case .yearly:
                // 6-month buckets: Jan (1) and Jun (6)
                let semesterStartMonth = ((comps.month ?? 1) <= 6) ? 1 : 6
                return DateComponents(year: comps.year, month: semesterStartMonth)
            }
        }

        let reduced: [RateDataPoint] = grouped.compactMap { key, values in
            guard let latest = values.max(by: { $0.date < $1.date }) else { return nil }
            let date: Date
            switch granularity {
            case .monthly:
                date = calendar.date(from: DateComponents(year: key.year, month: key.month, day: 1)) ?? latest.date
            case .yearly:
                date = calendar.date(from: DateComponents(year: key.year, month: key.month, day: 1)) ?? latest.date
            }
            return RateDataPoint(date: date, rate: latest.rate)
        }

        return reduced.sorted { $0.date < $1.date }
    }
}

