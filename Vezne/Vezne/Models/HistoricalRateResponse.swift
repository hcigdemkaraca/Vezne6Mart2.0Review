//
//  HistoricalRateResponse.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Historical Rate Response

/// Decoded response from the Frankfurter time-series API.
/// Example: `GET https://api.frankfurter.app/2024-01-01..2024-06-01?from=USD&to=TRY`
struct HistoricalRateResponse: Codable, Sendable {
    let amount: Double
    let base: String
    let startDate: String
    let endDate: String
    let rates: [String: [String: Double]]

    enum CodingKeys: String, CodingKey {
        case amount, base, rates
        case startDate = "start_date"
        case endDate = "end_date"
    }
}
