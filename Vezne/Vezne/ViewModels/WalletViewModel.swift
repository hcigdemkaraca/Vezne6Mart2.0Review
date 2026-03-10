//
//  WalletViewModel.swift
//  DovizDonusturApp
//

import Foundation
import Observation

// MARK: - Wallet ViewModel

/// Manages the user's currency wallet / portfolio.
///
/// - Persists entries in `UserDefaults`.
/// - Fetches live exchange rates to compute current TRY values.
/// - Exposes portfolio-level and entry-level gain/loss metrics.
/// - Auto-refreshes rates periodically.
@Observable
final class WalletViewModel {

    // MARK: - State

    var entries: [WalletEntry] = []

    /// Live rates: currency code → TRY per 1 unit.
    var currentRatesToTRY: [String: Double] = [:]

    var isLoading: Bool = false
    var errorMessage: String?
    var lastUpdated: Date?
    var isOfflineMode: Bool = false

    /// Controls the "Add Metal" sheet presentation.
    var showAddMetalSheet: Bool = false

    /// Incremented on every successful rate fetch; used to drive view animations.
    var rateRefreshToken: Int = 0

    // MARK: - Private

    private let currencyService: CurrencyServiceProtocol
    private let cacheService: CacheService

    // MARK: - Init

    init(
        currencyService: CurrencyServiceProtocol = CurrencyService(),
        cacheService: CacheService = CacheService()
    ) {
        self.currencyService = currencyService
        self.cacheService = cacheService
        loadEntries()
    }

    // MARK: - Portfolio Computed Properties

    var hasEntries: Bool { !entries.isEmpty }
    var hasRates: Bool { !currentRatesToTRY.isEmpty }

    /// Total current portfolio value in TRY.
    var totalCurrentValueTRY: Double {
        entries.reduce(0) { $0 + currentValueTRY(for: $1) }
    }

    /// Total amount originally spent in TRY.
    var totalPurchaseValueTRY: Double {
        entries.reduce(0) { $0 + $1.purchaseValueTRY }
    }

    /// Absolute gain/loss in TRY.
    var totalGainLoss: Double {
        totalCurrentValueTRY - totalPurchaseValueTRY
    }

    /// Percentage gain/loss.
    var totalGainLossPercent: Double {
        guard totalPurchaseValueTRY > 0 else { return 0 }
        return (totalGainLoss / totalPurchaseValueTRY) * 100
    }

    var isPositiveTotal: Bool { totalGainLoss >= 0 }

    // MARK: - Entry-Level Computed

    /// Current value of a single entry in TRY.
    func currentValueTRY(for entry: WalletEntry) -> Double {
        guard let rate = currentRatesToTRY[entry.currencyCode] else {
            return entry.purchaseValueTRY // Fallback to purchase value
        }
        return entry.amount * rate
    }

    /// Current rate for display (e.g. "1 EUR = 38.50 TRY").
    func currentRate(for entry: WalletEntry) -> Double? {
        currentRatesToTRY[entry.currencyCode]
    }

    func gainLoss(for entry: WalletEntry) -> Double {
        currentValueTRY(for: entry) - entry.purchaseValueTRY
    }

    func gainLossPercent(for entry: WalletEntry) -> Double {
        guard entry.purchaseValueTRY > 0 else { return 0 }
        return (gainLoss(for: entry) / entry.purchaseValueTRY) * 100
    }

    /// The absolute TRY difference for a single entry.
    func gainLossTRY(for entry: WalletEntry) -> Double {
        gainLoss(for: entry)
    }

    // MARK: - Actions

    /// Adds a fiat currency entry to the wallet.
    func addEntry(
        currency: Currency,
        amount: Double,
        rateToTRY: Double,
        purchaseDate: Date = .now
    ) {
        let entry = WalletEntry(
            id: UUID(),
            currencyCode: currency.code,
            currencyName: currency.name,
            currencyFlag: currency.flag,
            amount: amount,
            purchaseRateToTRY: rateToTRY,
            dateAdded: purchaseDate
        )
        entries.append(entry)
        saveEntries()
        HapticManager.success()
    }

    /// Adds a precious-metal entry to the wallet (amount in grams).
    func addMetalEntry(
        metal: PreciousMetal,
        grams: Double,
        rateToTRY: Double? = nil,
        purchaseDate: Date = .now
    ) {
        let effectiveRate = rateToTRY ?? currentRatesToTRY[metal.code] ?? 0
        guard effectiveRate > 0 else { return }

        let entry = WalletEntry(
            id: UUID(),
            currencyCode: metal.code,
            currencyName: metal.name,
            currencyFlag: metal.icon,
            amount: grams,
            purchaseRateToTRY: effectiveRate,
            dateAdded: purchaseDate
        )
        entries.append(entry)
        saveEntries()
        HapticManager.success()
    }

    /// Adds a custom metal-like entry (e.g. Çeyrek Altın) with explicit unit rate.
    func addCustomMetalEntry(
        code: String,
        name: String,
        icon: String,
        amount: Double,
        rateToTRY: Double,
        purchaseDate: Date = .now
    ) {
        guard amount > 0, rateToTRY > 0 else { return }
        let entry = WalletEntry(
            id: UUID(),
            currencyCode: code,
            currencyName: name,
            currencyFlag: icon,
            amount: amount,
            purchaseRateToTRY: rateToTRY,
            dateAdded: purchaseDate
        )
        entries.append(entry)
        saveEntries()
        HapticManager.success()
    }

    /// Removes entries at the given offsets.
    func removeEntries(at offsets: IndexSet) {
        for index in offsets.sorted().reversed() {
            entries.remove(at: index)
        }
        saveEntries()
        HapticManager.lightImpact()
    }

    /// Sells a partial amount from a specific lot (entry).
    /// This preserves other lots and keeps their P/L independent.
    @discardableResult
    func sellAmount(from entryID: UUID, amount: Double) -> Bool {
        guard amount > 0,
              let idx = entries.firstIndex(where: { $0.id == entryID }) else {
            return false
        }

        // Cannot sell more than the selected lot amount.
        guard amount <= entries[idx].amount else {
            return false
        }

        entries[idx].amount -= amount

        // If entire lot is sold, remove that lot.
        if entries[idx].amount <= 0.0000001 {
            entries.remove(at: idx)
        }

        saveEntries()
        HapticManager.success()
        return true
    }

    /// Sells a currency amount using FIFO (oldest lots first).
    /// This is the most predictable strategy for users and accounting reports.
    @discardableResult
    func sellAmountFIFO(currencyCode: String, amount: Double) -> Bool {
        guard amount > 0 else { return false }

        // Available amount for this currency across all lots.
        let available = entries
            .filter { $0.currencyCode == currencyCode }
            .reduce(0.0) { $0 + $1.amount }

        guard amount <= available else { return false }

        // Oldest lots first.
        let sortedIndexes = entries.indices
            .filter { entries[$0].currencyCode == currencyCode }
            .sorted { entries[$0].dateAdded < entries[$1].dateAdded }

        var remaining = amount
        for idx in sortedIndexes {
            guard remaining > 0 else { break }
            let lotAmount = entries[idx].amount
            let soldFromLot = min(lotAmount, remaining)
            entries[idx].amount -= soldFromLot
            remaining -= soldFromLot
        }

        // Remove fully sold lots.
        entries.removeAll { $0.amount <= 0.0000001 }

        saveEntries()
        HapticManager.success()
        return true
    }

    /// Total amount of a single currency code across all lots.
    func totalAmount(for currencyCode: String) -> Double {
        entries
            .filter { $0.currencyCode == currencyCode }
            .reduce(0.0) { $0 + $1.amount }
    }

    // MARK: - Networking

    /// Fetches live exchange rates AND precious-metal prices,
    /// converting everything to "X → TRY" format.
    func loadRates() async {
        isLoading = true
        errorMessage = nil

        do {
            let tryRates = try await fetchLiveTRYRatesWithRetry(maxRetries: 2)
            self.currentRatesToTRY = tryRates
            self.lastUpdated = .now
            self.rateRefreshToken += 1
            self.isOfflineMode = false
            cacheService.saveRates(tryRates)
        } catch {
            if let cached = cacheService.loadCachedRates() {
                self.currentRatesToTRY = cached.rates
                self.lastUpdated = cached.lastUpdated
                self.rateRefreshToken += 1
                self.isOfflineMode = true
                self.errorMessage = nil
            } else {
                self.errorMessage = "Kurlar güncellenemedi."
            }
        }

        isLoading = false
    }

    // MARK: - Live Rate Fetch

    private func fetchLiveTRYRatesWithRetry(maxRetries: Int) async throws -> [String: Double] {
        var attempt = 0
        var lastError: Error?

        while attempt <= maxRetries {
            do {
                return try await fetchLiveTRYRates()
            } catch {
                lastError = error
                attempt += 1
                if attempt <= maxRetries {
                    try? await Task.sleep(nanoseconds: 1_000_000_000) // 1s
                }
            }
        }

        throw lastError ?? CurrencyError.invalidResponse
    }

    private func fetchLiveTRYRates() async throws -> [String: Double] {
        // 1) Fiat rates from Frankfurter (base = USD).
        let response = try await currencyService.fetchRates(base: "USD")

        var allRates = response.rates
        allRates["USD"] = 1.0

        guard let tryPerUsd = allRates["TRY"], tryPerUsd > 0 else {
            throw CurrencyError.invalidResponse
        }

        // Convert each fiat rate to "1 X = ? TRY".
        var tryRates: [String: Double] = [:]
        for (code, usdRate) in allRates where usdRate > 0 {
            tryRates[code] = tryPerUsd / usdRate
        }

        // 2) Precious-metal spot prices from Swissquote (USD per troy ounce).
        //    Convert to TRY per gram and merge into the same dictionary.
        do {
            let metalPricesUSD = try await MetalService.fetchSpotPricesUSD()
            let metalTRYPerGram = MetalService.convertToTRYPerGram(
                usdPrices: metalPricesUSD,
                usdToTRY: tryPerUsd
            )
            for (code, tryPerGram) in metalTRYPerGram {
                tryRates[code] = tryPerGram
            }

            if let goldPerGram = tryRates["XAU"], goldPerGram > 0 {
                for product in MetalData.goldProducts {
                    tryRates[product.code] = goldPerGram * product.gramsPerUnit
                }
            }
        } catch {
            // Metal prices failed — continue with fiat rates only.
        }

        return tryRates
    }

    // MARK: - Persistence

    private static let storageKey = "wallet_entries_v1"

    private func saveEntries() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func loadEntries() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let saved = try? JSONDecoder().decode([WalletEntry].self, from: data)
        else { return }
        entries = saved
    }

    // MARK: - Formatting

    /// Formats a TRY value as "₺1.234,56".
    func formatTRY(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "TRY"
        formatter.currencySymbol = "₺"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "₺0,00"
    }

    /// Formats a currency amount like "100,00".
    func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "0"
    }

    /// Formats a rate like "38,4560".
    func formatRate(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 4
        formatter.maximumFractionDigits = 4
        return formatter.string(from: NSNumber(value: value)) ?? "0"
    }

    // MARK: - Metal Helpers

    /// Returns `true` if the entry represents a precious metal.
    func isMetal(_ entry: WalletEntry) -> Bool {
        MetalData.isMetal(entry.currencyCode)
    }

    /// User-friendly amount label – "10,00 gram" for metals, "100,00 EUR" for fiat.
    func amountLabel(for entry: WalletEntry) -> String {
        if let product = MetalData.goldProduct(for: entry.currencyCode) {
            switch product.unit {
            case .gram:
                return "\(formatAmount(entry.amount)) gram"
            case .piece:
                return "\(formatAmount(entry.amount)) adet"
            }
        }

        if isMetal(entry) {
            return "\(formatAmount(entry.amount)) gram"
        } else {
            return "\(formatAmount(entry.amount)) \(entry.currencyCode)"
        }
    }

    /// User-friendly rate unit – "TRY/gr" for metals, "TRY" for fiat.
    func rateUnit(for entry: WalletEntry) -> String {
        if let product = MetalData.goldProduct(for: entry.currencyCode) {
            return product.unit == .piece ? "TRY/adet" : "TRY/gr"
        }
        return isMetal(entry) ? "TRY/gr" : "TRY"
    }
}
