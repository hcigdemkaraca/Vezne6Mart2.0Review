//
//  Currency.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Currency Model

/// Represents a world currency with its ISO code, display name, and flag emoji.
struct Currency: Identifiable, Hashable, Sendable {
    var id: String { code }

    /// ISO 4217 currency code (e.g., "USD", "EUR", "TRY")
    let code: String

    /// Human-readable currency name (e.g., "US Dollar")
    let name: String

    /// Flag emoji representing the currency's country or region
    let flag: String

    /// Number of decimal places typically used when displaying this currency.
    var decimalPlaces: Int {
        switch code {
        case "JPY", "KRW", "ISK":
            return 0
        default:
            return 2
        }
    }
}
