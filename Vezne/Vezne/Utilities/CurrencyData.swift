//
//  CurrencyData.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Static Currency Data

/// Provides the full list of supported currencies.
/// These match the currencies available from the Frankfurter API.
enum CurrencyData {

    /// Default base currency shown on first launch.
    static let defaultBase = Currency(code: "USD", name: "US Dollar", flag: "🇺🇸")

    /// Default target currency shown on first launch.
    static let defaultTarget = Currency(code: "TRY", name: "Turkish Lira", flag: "🇹🇷")

    /// All supported currencies. Most-used currencies pinned to the top,
    /// the rest sorted alphabetically by code.
    static let all: [Currency] = [
        // Pinned – most used
        Currency(code: "USD", name: "US Dollar", flag: "🇺🇸"),
        Currency(code: "EUR", name: "Euro", flag: "🇪🇺"),
        Currency(code: "GBP", name: "British Pound", flag: "🇬🇧"),
        Currency(code: "TRY", name: "Turkish Lira", flag: "🇹🇷"),
        // Alphabetical
        Currency(code: "AUD", name: "Australian Dollar", flag: "🇦🇺"),
        Currency(code: "BGN", name: "Bulgarian Lev", flag: "🇧🇬"),
        Currency(code: "BRL", name: "Brazilian Real", flag: "🇧🇷"),
        Currency(code: "CAD", name: "Canadian Dollar", flag: "🇨🇦"),
        Currency(code: "CHF", name: "Swiss Franc", flag: "🇨🇭"),
        Currency(code: "CNY", name: "Chinese Yuan", flag: "🇨🇳"),
        Currency(code: "CZK", name: "Czech Koruna", flag: "🇨🇿"),
        Currency(code: "DKK", name: "Danish Krone", flag: "🇩🇰"),
        Currency(code: "HKD", name: "Hong Kong Dollar", flag: "🇭🇰"),
        Currency(code: "HUF", name: "Hungarian Forint", flag: "🇭🇺"),
        Currency(code: "IDR", name: "Indonesian Rupiah", flag: "🇮🇩"),
        Currency(code: "ILS", name: "Israeli Shekel", flag: "🇮🇱"),
        Currency(code: "INR", name: "Indian Rupee", flag: "🇮🇳"),
        Currency(code: "ISK", name: "Icelandic Króna", flag: "🇮🇸"),
        Currency(code: "JPY", name: "Japanese Yen", flag: "🇯🇵"),
        Currency(code: "KRW", name: "South Korean Won", flag: "🇰🇷"),
        Currency(code: "MXN", name: "Mexican Peso", flag: "🇲🇽"),
        Currency(code: "MYR", name: "Malaysian Ringgit", flag: "🇲🇾"),
        Currency(code: "NOK", name: "Norwegian Krone", flag: "🇳🇴"),
        Currency(code: "NZD", name: "New Zealand Dollar", flag: "🇳🇿"),
        Currency(code: "PHP", name: "Philippine Peso", flag: "🇵🇭"),
        Currency(code: "PLN", name: "Polish Złoty", flag: "🇵🇱"),
        Currency(code: "RON", name: "Romanian Leu", flag: "🇷🇴"),
        Currency(code: "SEK", name: "Swedish Krona", flag: "🇸🇪"),
        Currency(code: "SGD", name: "Singapore Dollar", flag: "🇸🇬"),
        Currency(code: "THB", name: "Thai Baht", flag: "🇹🇭"),
        Currency(code: "ZAR", name: "South African Rand", flag: "🇿🇦"),
    ]
}
