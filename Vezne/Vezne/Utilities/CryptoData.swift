//
//  CryptoData.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Static Crypto Data

/// Provides the full list of supported cryptocurrencies.
/// CoinGecko IDs, brand colours, and symbols are hard-coded.
enum CryptoData {

    /// Default base crypto shown on first launch.
    static let defaultBase = all.first { $0.symbol == "BTC" }!

    /// All supported cryptocurrencies.
    static let all: [CryptoCurrency] = [
        CryptoCurrency(
            coinGeckoId: "avalanche-2", symbol: "AVAX", name: "Avalanche",
            iconLetter: "A", hexColor: "E84142", currencySymbol: "AVAX"
        ),
        CryptoCurrency(
            coinGeckoId: "bitcoin", symbol: "BTC", name: "Bitcoin",
            iconLetter: "₿", hexColor: "F7931A", currencySymbol: "₿"
        ),
        CryptoCurrency(
            coinGeckoId: "binancecoin", symbol: "BNB", name: "Binance",
            iconLetter: "B", hexColor: "F3BA2F", currencySymbol: "BNB"
        ),
        CryptoCurrency(
            coinGeckoId: "cardano", symbol: "ADA", name: "Cardano",
            iconLetter: "A", hexColor: "0033AD", currencySymbol: "₳"
        ),
        CryptoCurrency(
            coinGeckoId: "chainlink", symbol: "LINK", name: "Chainlink",
            iconLetter: "L", hexColor: "2A5ADA", currencySymbol: "LINK"
        ),
        CryptoCurrency(
            coinGeckoId: "dogecoin", symbol: "DOGE", name: "Dogecoin",
            iconLetter: "D", hexColor: "C2A633", currencySymbol: "Ð"
        ),
        CryptoCurrency(
            coinGeckoId: "ethereum", symbol: "ETH", name: "Ethereum",
            iconLetter: "Ξ", hexColor: "627EEA", currencySymbol: "Ξ"
        ),
        CryptoCurrency(
            coinGeckoId: "litecoin", symbol: "LTC", name: "Litecoin",
            iconLetter: "Ł", hexColor: "345D9D", currencySymbol: "Ł"
        ),
        CryptoCurrency(
            coinGeckoId: "polygon-ecosystem-token", symbol: "POL", name: "Polygon",
            iconLetter: "P", hexColor: "8247E5", currencySymbol: "POL"
        ),
        CryptoCurrency(
            coinGeckoId: "optimism", symbol: "OP", name: "Optimism",
            iconLetter: "O", hexColor: "FF0420", currencySymbol: "OP"
        ),
        CryptoCurrency(
            coinGeckoId: "polkadot", symbol: "DOT", name: "Polkadot",
            iconLetter: "D", hexColor: "E6007A", currencySymbol: "DOT"
        ),
        CryptoCurrency(
            coinGeckoId: "ripple", symbol: "XRP", name: "Ripple",
            iconLetter: "X", hexColor: "23292F", currencySymbol: "XRP"
        ),
        CryptoCurrency(
            coinGeckoId: "solana", symbol: "SOL", name: "Solana",
            iconLetter: "S", hexColor: "9945FF", currencySymbol: "SOL"
        ),
        CryptoCurrency(
            coinGeckoId: "tron", symbol: "TRX", name: "TRON",
            iconLetter: "T", hexColor: "EF0027", currencySymbol: "TRX"
        ),
        CryptoCurrency(
            coinGeckoId: "uniswap", symbol: "UNI", name: "Uniswap",
            iconLetter: "U", hexColor: "FF007A", currencySymbol: "UNI"
        ),
    ]

    /// Comma-separated CoinGecko IDs used in the API request.
    static var allCoinGeckoIds: String {
        all.map(\.coinGeckoId).joined(separator: ",")
    }
}
