//
//  MetalService.swift
//  DovizDonusturApp
//

import Foundation

// MARK: - Swissquote Response Models

/// Top-level element from the Swissquote forex feed.
struct SwissquoteQuote: Codable, Sendable {
    let spreadProfilePrices: [SwissquoteSpread]
    let ts: Int64
}

/// Bid/Ask for a single spread profile.
struct SwissquoteSpread: Codable, Sendable {
    let spreadProfile: String
    let bid: Double
    let ask: Double
}

// MARK: - Metal Service

/// Fetches live precious-metal spot prices from the Swissquote public forex feed.
///
/// Endpoint: `forex-data-feed.swissquote.com/public-quotes/bboquotes/instrument/{METAL}/USD`
/// Returns USD price per **troy ounce** (31.1035 g).
/// Free, no authentication required.
struct MetalService: Sendable {

    private static let baseURL = "https://forex-data-feed.swissquote.com/public-quotes/bboquotes/instrument"

    /// Fetches USD spot prices for all four supported metals.
    ///
    /// - Returns: Dictionary mapping metal code → USD per troy ounce.
    ///   e.g. `["XAU": 2650.50, "XAG": 31.20, ...]`
    static func fetchSpotPricesUSD() async throws -> [String: Double] {
        let codes = MetalData.all.map(\.code)
        var prices: [String: Double] = [:]

        for code in codes {
            guard let url = URL(string: "\(baseURL)/\(code)/USD") else { continue }

            do {
                let (data, response) = try await URLSession.shared.data(from: url)

                guard let http = response as? HTTPURLResponse,
                      (200...299).contains(http.statusCode) else { continue }

                let quotes = try JSONDecoder().decode([SwissquoteQuote].self, from: data)

                // Take the first quote's "premium" spread and average bid/ask.
                if let quote = quotes.first,
                   let premium = quote.spreadProfilePrices.first(where: {
                       $0.spreadProfile == "premium"
                   }) {
                    let mid = (premium.bid + premium.ask) / 2.0
                    prices[code] = mid
                }
            } catch {
                // Individual metal failed; continue with the others.
                continue
            }
        }

        return prices
    }

    /// Converts USD-per-ounce prices to TRY-per-gram.
    ///
    /// - Parameters:
    ///   - usdPrices: Metal code → USD per troy ounce.
    ///   - usdToTRY:  How many TRY one USD buys.
    /// - Returns: Metal code → TRY per gram.
    static func convertToTRYPerGram(
        usdPrices: [String: Double],
        usdToTRY: Double
    ) -> [String: Double] {
        var result: [String: Double] = [:]
        for (code, usdPerOunce) in usdPrices {
            let usdPerGram = usdPerOunce / MetalData.troyOunceToGrams
            result[code] = usdPerGram * usdToTRY
        }
        return result
    }
}
