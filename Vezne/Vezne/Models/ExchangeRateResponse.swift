//
//  ExchangeRateResponse.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - API Response

/// Decoded response from the Frankfurter API.
/// Example endpoint: `GET https://api.frankfurter.app/latest?from=USD`
struct ExchangeRateResponse: Codable, Sendable {
    let amount: Double
    let base: String
    let date: String
    let rates: [String: Double]
}

// MARK: - Cached Rates

/// Locally persisted exchange rates with a timestamp for offline support.
struct CachedRates: Codable, Sendable {
    let rates: [String: Double]
    let lastUpdated: Date
}
