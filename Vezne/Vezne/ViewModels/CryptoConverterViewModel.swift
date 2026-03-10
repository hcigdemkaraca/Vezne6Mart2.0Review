//
//  CryptoConverterViewModel.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation
import Observation

// MARK: - ViewModel

/// Drives the crypto converter list screen.
/// Shows one base cryptocurrency converted into many targets simultaneously.
@Observable
final class CryptoConverterViewModel {

    // MARK: - State

    /// The base (source) cryptocurrency.
    var baseCrypto: CryptoCurrency = CryptoData.defaultBase

    /// Amount text entered by the user for the base crypto.
    var baseAmountText: String = "1"

    /// Ordered list of target crypto CoinGecko IDs chosen by the user.
    var selectedCryptoIds: [String] = []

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

    /// USD prices keyed by CoinGecko ID. e.g. { "bitcoin": 95000.0, ... }
    private var prices: [String: Double] = [:]

    private let cryptoService: CryptoServiceProtocol
    private let cacheService: CacheService

    private let savedIdsKey = "crypto_converter_selected_ids"

    /// Default crypto targets on first launch.
    private static let defaultIds = [
        "avalanche-2", "binancecoin", "bitcoin", "litecoin",
        "polygon-ecosystem-token", "optimism", "ripple", "solana"
    ]

    // MARK: - Init

    init(
        cryptoService: CryptoServiceProtocol = CryptoService(),
        cacheService: CacheService = CacheService()
    ) {
        self.cryptoService = cryptoService
        self.cacheService = cacheService

        if let saved = UserDefaults.standard.stringArray(forKey: savedIdsKey), !saved.isEmpty {
            self.selectedCryptoIds = saved
        } else {
            self.selectedCryptoIds = Self.defaultIds
        }
    }

    // MARK: - Computed

    /// Resolved `CryptoCurrency` objects for the selected IDs (excluding base).
    var selectedCryptos: [CryptoCurrency] {
        selectedCryptoIds
            .filter { $0 != baseCrypto.coinGeckoId }
            .compactMap { cid in CryptoData.all.first { $0.coinGeckoId == cid } }
    }

    /// Filtered list based on search text.
    var filteredCryptos: [CryptoCurrency] {
        let list = selectedCryptos
        guard !searchText.isEmpty else { return list }
        let query = searchText.lowercased()
        return list.filter {
            $0.symbol.lowercased().contains(query)
            || $0.name.lowercased().contains(query)
        }
    }

    /// Cryptos that haven't been added yet (for the "+" sheet).
    var availableCryptos: [CryptoCurrency] {
        CryptoData.all.filter { crypto in
            !selectedCryptoIds.contains(crypto.coinGeckoId)
        }
    }

    var hasPrices: Bool { !prices.isEmpty }

    /// Parsed base amount.
    private var baseAmount: Double {
        let text = baseAmountText
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        if let n = formatter.number(from: text) { return n.doubleValue }
        return Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    // MARK: - Networking

    /// Fetches the latest USD prices for all supported cryptos.
    func loadPrices() async {
        isLoading = true
        errorMessage = nil

        do {
            let fetched = try await cryptoService.fetchPrices(ids: CryptoData.allCoinGeckoIds)
            self.prices = fetched
            self.lastUpdated = .now
            self.isOfflineMode = false
            cacheService.saveCryptoPrices(fetched)
            HapticManager.success()
        } catch {
            if let cached = cacheService.loadCachedCryptoPrices() {
                self.prices = cached.prices
                self.lastUpdated = cached.lastUpdated
                self.isOfflineMode = true
            } else {
                self.errorMessage = "Kripto fiyatları alınamadı. Lütfen internet bağlantınızı kontrol edin."
            }
            HapticManager.error()
        }

        isLoading = false
    }

    // MARK: - Conversion Helpers

    /// Returns the converted amount string for a target crypto.
    ///
    /// Cross-rate: if base BTC = $95000 and target ETH = $2800,
    /// then 1 BTC = 95000/2800 = 33.93 ETH.
    func convertedAmount(for crypto: CryptoCurrency) -> String {
        guard let basePrice = prices[baseCrypto.coinGeckoId],
              let targetPrice = prices[crypto.coinGeckoId],
              targetPrice > 0
        else { return "–" }

        let result = baseAmount * (basePrice / targetPrice)
        return formatCryptoAmount(result)
    }

    /// Returns the 1-unit rate text, e.g. "1 AVAX = 0.06 BNB".
    func rateText(for crypto: CryptoCurrency) -> String {
        guard let basePrice = prices[baseCrypto.coinGeckoId],
              let targetPrice = prices[crypto.coinGeckoId],
              targetPrice > 0
        else { return "" }

        let rate = basePrice / targetPrice
        return "1 \(baseCrypto.symbol) = \(formatCryptoAmount(rate)) \(crypto.symbol)"
    }

    // MARK: - List Management

    func addCrypto(_ crypto: CryptoCurrency) {
        guard !selectedCryptoIds.contains(crypto.coinGeckoId) else { return }
        selectedCryptoIds.append(crypto.coinGeckoId)
        saveIds()
        showAddSheet = false
        HapticManager.selectionChanged()
    }

    func removeCryptos(at offsets: IndexSet) {
        let idsToRemove = offsets.map { filteredCryptos[$0].coinGeckoId }
        selectedCryptoIds.removeAll { idsToRemove.contains($0) }
        saveIds()
    }

    func moveCryptos(from source: IndexSet, to destination: Int) {
        let items = source.sorted().map { selectedCryptoIds[$0] }
        for index in source.sorted().reversed() {
            selectedCryptoIds.remove(at: index)
        }
        let insertAt = min(destination, selectedCryptoIds.count)
        selectedCryptoIds.insert(contentsOf: items, at: insertAt)
        saveIds()
    }

    func selectBaseCrypto(_ crypto: CryptoCurrency) {
        baseCrypto = crypto
        showBasePicker = false
        HapticManager.selectionChanged()
    }

    // MARK: - Formatting

    /// Formats a crypto amount with appropriate precision.
    private func formatCryptoAmount(_ value: Double) -> String {
        if value == 0 { return "0" }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal

        if value >= 1000 {
            formatter.maximumFractionDigits = 2
        } else if value >= 1 {
            formatter.maximumFractionDigits = 2
        } else if value >= 0.01 {
            formatter.maximumFractionDigits = 4
        } else {
            formatter.maximumFractionDigits = 8
        }

        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    // MARK: - Persistence

    private func saveIds() {
        UserDefaults.standard.set(selectedCryptoIds, forKey: savedIdsKey)
    }
}
