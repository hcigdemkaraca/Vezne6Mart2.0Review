//
//  MultiConverterViewModel.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation
import Observation

// MARK: - ViewModel

/// Drives the multi-currency converter list, showing one base currency
/// converted into many targets simultaneously.
@Observable
final class MultiConverterViewModel {

    // MARK: - State

    /// The base (source) currency.
    var baseCurrency: Currency = CurrencyData.defaultBase

    /// Amount text entered by the user.
    var baseAmountText: String = "1"

    /// Ordered list of target currency codes chosen by the user.
    var selectedCurrencyCodes: [String] = []

    /// Filter text in the search bar.
    var searchText: String = ""

    /// Sheet / editing controls.
    var showAddSheet: Bool = false
    var showBasePicker: Bool = false

    /// Network state.
    var isLoading: Bool = false
    var lastUpdated: Date?
    var isOfflineMode: Bool = false
    var errorMessage: String?

    // MARK: - Private

    private var rates: [String: Double] = [:]
    private let currencyService: CurrencyServiceProtocol
    private let cacheService: CacheService

    private let savedCodesKey = "multi_converter_selected_codes"

    /// Default currencies shown on first launch.
    private static let defaultCodes = ["EUR", "GBP", "TRY", "JPY", "CHF", "CAD", "AUD", "CNY"]

    // MARK: - Init

    init(
        currencyService: CurrencyServiceProtocol = CurrencyService(),
        cacheService: CacheService = CacheService()
    ) {
        self.currencyService = currencyService
        self.cacheService = cacheService

        // Restore saved currency selection or use defaults.
        if let saved = UserDefaults.standard.stringArray(forKey: savedCodesKey), !saved.isEmpty {
            self.selectedCurrencyCodes = saved
        } else {
            self.selectedCurrencyCodes = Self.defaultCodes
        }
    }

    // MARK: - Computed

    /// Resolved `Currency` objects for the selected codes.
    var selectedCurrencies: [Currency] {
        selectedCurrencyCodes.compactMap { code in
            CurrencyData.all.first { $0.code == code }
        }
    }

    /// Filtered list based on search text.
    var filteredCurrencies: [Currency] {
        let list = selectedCurrencies
        guard !searchText.isEmpty else { return list }
        let query = searchText.lowercased()
        return list.filter {
            $0.code.lowercased().contains(query)
            || $0.name.lowercased().contains(query)
        }
    }

    /// Currencies that haven't been added yet (for the "+" sheet).
    var availableCurrencies: [Currency] {
        CurrencyData.all.filter { currency in
            currency.code != baseCurrency.code
            && !selectedCurrencyCodes.contains(currency.code)
        }
    }

    var hasRates: Bool { !rates.isEmpty }

    /// Parsed base amount.
    private var baseAmount: Double {
        let text = baseAmountText
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        if let n = formatter.number(from: text) { return n.doubleValue }
        return Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    // MARK: - Networking

    /// Fetches latest rates (same as ConverterViewModel, independent fetch).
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
            HapticManager.success()
        } catch {
            if let cached = cacheService.loadCachedRates() {
                self.rates = cached.rates
                self.lastUpdated = cached.lastUpdated
                self.isOfflineMode = true
            } else {
                self.errorMessage = "Kurlar alınamadı. İnternet bağlantınızı kontrol edin."
            }
            HapticManager.error()
        }

        isLoading = false
    }

    // MARK: - Conversion Helpers

    /// Returns the converted amount string for a target currency.
    func convertedAmount(for currency: Currency) -> String {
        guard let baseRate = rates[baseCurrency.code],
              let targetRate = rates[currency.code],
              baseRate > 0
        else { return "–" }

        let result = baseAmount * (targetRate / baseRate)

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = currency.decimalPlaces
        formatter.maximumFractionDigits = currency.decimalPlaces
        return formatter.string(from: NSNumber(value: result))
            ?? String(format: "%.\(currency.decimalPlaces)f", result)
    }

    /// Returns the 1-unit rate text, e.g. "1 USD = 36.25 TRY".
    func rateText(for currency: Currency) -> String {
        guard let baseRate = rates[baseCurrency.code],
              let targetRate = rates[currency.code],
              baseRate > 0
        else { return "" }

        let rate = targetRate / baseRate
        let formatted: String
        if rate >= 1000 {
            formatted = String(format: "%.2f", rate)
        } else if rate >= 1 {
            formatted = String(format: "%.4f", rate)
        } else {
            formatted = String(format: "%.6f", rate)
        }
        return "1 \(baseCurrency.code) = \(formatted) \(currency.code)"
    }

    // MARK: - List Management

    /// Adds a currency to the target list.
    func addCurrency(_ currency: Currency) {
        guard !selectedCurrencyCodes.contains(currency.code) else { return }
        selectedCurrencyCodes.append(currency.code)
        saveCodes()
        showAddSheet = false
        HapticManager.selectionChanged()
    }

    /// Removes currencies at the given offsets.
    func removeCurrencies(at offsets: IndexSet) {
        // Map filtered indices back to selectedCurrencyCodes indices.
        let codesToRemove = offsets.map { filteredCurrencies[$0].code }
        selectedCurrencyCodes.removeAll { codesToRemove.contains($0) }
        saveCodes()
    }

    /// Moves currencies for reordering (only works when search is empty).
    func moveCurrencies(from source: IndexSet, to destination: Int) {
        // Manual move: extract items, remove originals, re-insert at destination.
        let items = source.sorted().map { selectedCurrencyCodes[$0] }
        for index in source.sorted().reversed() {
            selectedCurrencyCodes.remove(at: index)
        }
        let insertAt = min(destination, selectedCurrencyCodes.count)
        selectedCurrencyCodes.insert(contentsOf: items, at: insertAt)
        saveCodes()
    }

    func selectBaseCurrency(_ currency: Currency) {
        baseCurrency = currency
        showBasePicker = false
        // Remove the new base from targets if it's there.
        selectedCurrencyCodes.removeAll { $0 == currency.code }
        saveCodes()
        HapticManager.selectionChanged()
    }

    // MARK: - Persistence

    private func saveCodes() {
        UserDefaults.standard.set(selectedCurrencyCodes, forKey: savedCodesKey)
    }
}
