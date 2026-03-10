//
//  CryptoCurrency.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - CryptoCurrency Model

/// Represents a single cryptocurrency with branding information.
struct CryptoCurrency: Identifiable, Hashable, Sendable {
    var id: String { coinGeckoId }

    /// CoinGecko API identifier (e.g., "bitcoin", "avalanche-2").
    let coinGeckoId: String

    /// Ticker symbol (e.g., "BTC", "AVAX").
    let symbol: String

    /// Human-readable name (e.g., "Bitcoin", "Avalanche").
    let name: String

    /// One or two characters shown inside the coloured icon circle.
    let iconLetter: String

    /// Brand colour as a hex string without `#` (e.g., "F7931A").
    let hexColor: String

    /// Currency symbol for display (e.g., "₿", "Ξ").
    let currencySymbol: String

    // MARK: - Computed

    /// SwiftUI `Color` derived from `hexColor`.
    var color: Color { Color(hex: hexColor) }
}

// MARK: - Color+Hex

extension Color {
    /// Creates a `Color` from a 6-character hex string (e.g., "FF5733").
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        self.init(
            red:   Double((rgb >> 16) & 0xFF) / 255.0,
            green: Double((rgb >> 8)  & 0xFF) / 255.0,
            blue:  Double( rgb        & 0xFF) / 255.0
        )
    }
}
