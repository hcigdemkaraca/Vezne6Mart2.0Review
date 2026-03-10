//
//  ConverterViewModel.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation
import Observation

// MARK: - Active Field

/// Tracks which amount field the user is currently editing.
enum ActiveField: Hashable {
    case base
    case target
}

// MARK: - ViewModel

/// Drives the main 1-to-1 converter screen.
///
/// Responsibilities:
/// - Fetching and caching exchange rates
/// - Converting amounts in real-time
/// - Managing UI state (loading, errors, offline mode)
@Observable
final class ConverterViewModel {

    // MARK: - Published State

    var baseCurrency: Currency = CurrencyData.defaultBase
    var targetCurrency: Currency = CurrencyData.defaultTarget

    var baseAmountText: String = "1"
    var targetAmountText: String = ""
    var activeField: ActiveField = .base

    var isLoading: Bool = false
    var errorMessage: String?
    var lastUpdated: Date?
    var isOfflineMode: Bool = false

    var showBaseCurrencyPicker: Bool = false
    var showTargetCurrencyPicker: Bool = false

    // MARK: - Metal Prices

    /// Precious-metal prices in TRY per gram (e.g. "XAU" → 3580.0).
    var metalPricesTRYPerGram: [String: Double] = [:]

    /// Precious-metal prices in USD per troy ounce (e.g. "XAU" → 2650.0).
    var metalPricesUSDPerOunce: [String: Double] = [:]

    /// Whether metal prices have been fetched at least once.
    var hasMetalPrices: Bool { !metalPricesTRYPerGram.isEmpty }

    /// Live gram gold price in TRY (XAU), if available.
    var gramGoldPriceTRY: Double? { metalPricesTRYPerGram["XAU"] }

    /// Popular Turkish retail gold products, derived from gram gold.
    /// Values are approximate and intentionally shown as market-tracking guidance.
    var quarterGoldPriceTRY: Double? {
        guard let gram = gramGoldPriceTRY else { return nil }
        return gram * 1.75
    }

    var halfGoldPriceTRY: Double? {
        guard let gram = gramGoldPriceTRY else { return nil }
        return gram * 3.50
    }

    var fullGoldPriceTRY: Double? {
        guard let gram = gramGoldPriceTRY else { return nil }
        return gram * 7.00
    }

    var bullionGoldPriceTRY: Double? {
        guard let gram = gramGoldPriceTRY else { return nil }
        return gram
    }

    var republicGoldPriceTRY: Double? {
        guard let gram = gramGoldPriceTRY else { return nil }
        return gram * 7.216
    }

    // MARK: - Private

    private var rates: [String: Double] = [:]
    private let currencyService: CurrencyServiceProtocol
    private let cacheService: CacheService

    // MARK: - Init

    init(
        currencyService: CurrencyServiceProtocol = CurrencyService(),
        cacheService: CacheService = CacheService()
    ) {
        self.currencyService = currencyService
        self.cacheService = cacheService
    }

    // MARK: - Networking

    func loadRates() async {
        isLoading = true
        errorMessage = nil

        do {
            let response = try await currencyService.fetchRates(base: "USD")

            var allRates = response.rates
            allRates["USD"] = 1.0

            self.rates = allRates
            self.lastUpdated = .now
            self.isOfflineMode = false

            cacheService.saveRates(allRates)
            calculateConversion()

            // Fetch precious-metal prices (non-blocking).
            if let tryPerUsd = allRates["TRY"], tryPerUsd > 0 {
                do {
                    let usdPrices = try await MetalService.fetchSpotPricesUSD()
                    self.metalPricesUSDPerOunce = usdPrices
                    self.metalPricesTRYPerGram = MetalService.convertToTRYPerGram(
                        usdPrices: usdPrices,
                        usdToTRY: tryPerUsd
                    )
                } catch {
                    // Metal prices failed — not critical.
                }
            }

            HapticManager.success()
        } catch {
            if let cached = cacheService.loadCachedRates() {
                self.rates = cached.rates
                self.lastUpdated = cached.lastUpdated
                self.isOfflineMode = true
                calculateConversion()
            } else {
                // Last-resort fallback to keep the converter usable on first launch.
                self.rates = Self.bootstrapRates
                self.lastUpdated = .now
                self.isOfflineMode = true
                self.errorMessage = "Güncel kurlar alınamadı. Geçici kurlarla çalışılıyor."
                calculateConversion()
            }
            HapticManager.error()
        }

        isLoading = false
    }

    // MARK: - Conversion Logic

    func calculateConversion() {
        guard let baseRate = rates[baseCurrency.code],
              let targetRate = rates[targetCurrency.code]
        else { return }

        switch activeField {
        case .base:
            guard let amount = parseAmount(baseAmountText), amount >= 0 else {
                targetAmountText = ""
                return
            }
            let result = amount * (targetRate / baseRate)
            targetAmountText = formatAmount(result, for: targetCurrency)

        case .target:
            guard let amount = parseAmount(targetAmountText), amount >= 0 else {
                baseAmountText = ""
                return
            }
            let result = amount * (baseRate / targetRate)
            baseAmountText = formatAmount(result, for: baseCurrency)
        }
    }

    func baseAmountChanged() {
        guard activeField == .base else { return }
        calculateConversion()
        HapticManager.lightImpact()
    }

    func targetAmountChanged() {
        guard activeField == .target else { return }
        calculateConversion()
        HapticManager.lightImpact()
    }

    // MARK: - Actions

    func swapCurrencies() {
        let tempCurrency = baseCurrency
        baseCurrency = targetCurrency
        targetCurrency = tempCurrency

        let tempText = baseAmountText
        baseAmountText = targetAmountText
        targetAmountText = tempText

        activeField = .base
        calculateConversion()

        HapticManager.mediumImpact()
    }

    func selectBaseCurrency(_ currency: Currency) {
        baseCurrency = currency
        showBaseCurrencyPicker = false
        calculateConversion()
        HapticManager.selectionChanged()
    }

    func selectTargetCurrency(_ currency: Currency) {
        targetCurrency = currency
        showTargetCurrencyPicker = false
        calculateConversion()
        HapticManager.selectionChanged()
    }

    // MARK: - Display Helpers

    var rateDisplayText: String {
        guard let baseRate = rates[baseCurrency.code],
              let targetRate = rates[targetCurrency.code],
              baseRate > 0
        else { return "" }

        let rate = targetRate / baseRate
        let formatted = formatRate(rate)
        return "1 \(baseCurrency.code) = \(formatted) \(targetCurrency.code)"
    }

    var lastUpdatedText: String {
        guard let date = lastUpdated else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: .now)
    }

    var hasRates: Bool { !rates.isEmpty }

    /// Minimal startup rates used only when network + cache are unavailable.
    private static let bootstrapRates: [String: Double] = [
        "USD": 1.0,
        "TRY": 43.70,
        "EUR": 0.92,
        "GBP": 0.78
    ]

    // MARK: - Wallet Integration

    /// The parsed base amount (nil if empty or invalid input).
    var parsedBaseAmount: Double? {
        parseAmount(baseAmountText)
    }

    /// Rate from the current base currency to TRY.
    /// Returns 1.0 when the base currency is already TRY.
    /// Returns nil if rates haven't loaded yet.
    var baseCurrencyRateToTRY: Double? {
        if baseCurrency.code == "TRY" { return 1.0 }
        guard let tryRate = rates["TRY"],
              let baseRate = rates[baseCurrency.code],
              baseRate > 0 else { return nil }
        return tryRate / baseRate
    }

    // MARK: - Private Helpers

    private func parseAmount(_ text: String) -> Double? {
        if text.isEmpty { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        if let number = formatter.number(from: text) {
            return number.doubleValue
        }
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    private func formatAmount(_ value: Double, for currency: Currency) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = currency.decimalPlaces
        formatter.maximumFractionDigits = currency.decimalPlaces
        formatter.groupingSeparator = ""
        return formatter.string(from: NSNumber(value: value))
            ?? String(format: "%.\(currency.decimalPlaces)f", value)
    }

    private func formatRate(_ rate: Double) -> String {
        if rate >= 1000 {
            return String(format: "%.2f", rate)
        } else if rate >= 1 {
            return String(format: "%.4f", rate)
        } else {
            return String(format: "%.6f", rate)
        }
    }

    // MARK: - Metal Display Helpers

    /// Formats a TRY price (e.g. "₺7.091,34").
    func formatMetalTRY(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "TRY"
        formatter.currencySymbol = "₺"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "₺0,00"
    }

    /// Formats a USD price (e.g. "$2,650.50").
    func formatMetalUSD(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}
