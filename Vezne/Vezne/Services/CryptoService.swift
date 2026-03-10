//
//  CryptoService.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - CoinGecko Chart Response

/// Raw response from `/coins/{id}/market_chart`.
struct CoinGeckoChartResponse: Codable, Sendable {
    /// Each element is `[timestamp_ms, price]`.
    let prices: [[Double]]
}

// MARK: - Protocol

/// Abstracts the crypto price API for testability.
protocol CryptoServiceProtocol: Sendable {
    func fetchPrices(ids: String) async throws -> [String: Double]
    func fetchHistoricalPrices(coinId: String, days: Int) async throws -> [(date: Date, price: Double)]
}

// MARK: - Live Implementation

/// Fetches cryptocurrency prices from the CoinGecko free API.
struct CryptoService: CryptoServiceProtocol {

    private let baseURL = "https://api.coingecko.com/api/v3"

    /// Fetches USD prices for the given comma-separated CoinGecko IDs.
    ///
    /// - Parameter ids: e.g. "bitcoin,ethereum,avalanche-2"
    /// - Returns: Dictionary mapping CoinGecko ID → USD price.
    func fetchPrices(ids: String) async throws -> [String: Double] {
        guard let url = URL(
            string: "\(baseURL)/simple/price?ids=\(ids)&vs_currencies=usd"
        ) else {
            throw CurrencyError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode)
        else {
            throw CurrencyError.invalidResponse
        }

        // Response shape: { "bitcoin": { "usd": 95000 }, ... }
        let decoded: [String: [String: Double]]
        do {
            decoded = try JSONDecoder().decode([String: [String: Double]].self, from: data)
        } catch {
            throw CurrencyError.decodingFailed
        }

        // Flatten to { "bitcoin": 95000.0, ... }
        var prices: [String: Double] = [:]
        for (coinId, values) in decoded {
            if let usdPrice = values["usd"] {
                prices[coinId] = usdPrice
            }
        }
        return prices
    }

    // MARK: - Historical Prices

    /// Fetches historical USD prices for a single coin over the given number of days.
    ///
    /// Uses CoinGecko `/coins/{id}/market_chart` endpoint.
    /// Includes exponential back-off for CoinGecko's aggressive rate limiting.
    /// - Parameters:
    ///   - coinId: CoinGecko coin identifier (e.g. "bitcoin").
    ///   - days: Number of past days to retrieve.
    /// - Returns: Array of (date, usdPrice) tuples sorted chronologically.
    func fetchHistoricalPrices(coinId: String, days: Int) async throws -> [(date: Date, price: Double)] {
        guard let url = URL(
            string: "\(baseURL)/coins/\(coinId)/market_chart?vs_currency=usd&days=\(days)&precision=full"
        ) else {
            throw CurrencyError.invalidURL
        }

        // Retry up to 3 times with exponential back-off for rate limiting.
        var delaySeconds: UInt64 = 3
        let maxRetries = 3

        for attempt in 0...maxRetries {
            try Task.checkCancellation()

            let (data, response) = try await URLSession.shared.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw CurrencyError.invalidResponse
            }

            if httpResponse.statusCode == 429 {
                // Rate limited — wait and retry unless we've exhausted attempts.
                guard attempt < maxRetries else {
                    throw CurrencyError.invalidResponse
                }
                try await Task.sleep(nanoseconds: delaySeconds * 1_000_000_000)
                delaySeconds *= 2 // 3s → 6s → 12s
                continue
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw CurrencyError.invalidResponse
            }

            return try Self.parseChartData(data)
        }

        throw CurrencyError.invalidResponse
    }

    /// Parses CoinGecko chart JSON into (date, price) tuples.
    private static func parseChartData(_ data: Data) throws -> [(date: Date, price: Double)] {
        let decoded: CoinGeckoChartResponse
        do {
            decoded = try JSONDecoder().decode(CoinGeckoChartResponse.self, from: data)
        } catch {
            throw CurrencyError.decodingFailed
        }
        return decoded.prices.compactMap { pair in
            guard pair.count >= 2 else { return nil }
            let date = Date(timeIntervalSince1970: pair[0] / 1000.0)
            return (date: date, price: pair[1])
        }
    }
}

// MARK: - Cache Keys

extension CacheService {

    private static let cryptoKey = "cached_crypto_prices"
    private static let cryptoDateKey = "crypto_last_updated"

    /// Saves crypto prices (CoinGecko ID → USD).
    func saveCryptoPrices(_ prices: [String: Double]) {
        if let data = try? JSONEncoder().encode(prices) {
            UserDefaults.standard.set(data, forKey: Self.cryptoKey)
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: Self.cryptoDateKey)
        }
    }

    /// Loads previously cached crypto prices.
    func loadCachedCryptoPrices() -> (prices: [String: Double], lastUpdated: Date)? {
        guard let data = UserDefaults.standard.data(forKey: Self.cryptoKey),
              let prices = try? JSONDecoder().decode([String: Double].self, from: data)
        else { return nil }
        let ts = UserDefaults.standard.double(forKey: Self.cryptoDateKey)
        let date = ts > 0 ? Date(timeIntervalSince1970: ts) : .now
        return (prices, date)
    }
}
