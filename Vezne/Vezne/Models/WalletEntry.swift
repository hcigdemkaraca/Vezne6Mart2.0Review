//
//  WalletEntry.swift
//  DovizDonusturApp
//

import Foundation

// MARK: - Wallet Entry

/// A single foreign-currency holding in the user's wallet.
///
/// Stores the purchase rate so we can track gain/loss over time
/// as the exchange rate fluctuates.
struct WalletEntry: Identifiable, Codable, Sendable {

    let id: UUID

    /// ISO 4217 currency code (e.g. "EUR").
    let currencyCode: String

    /// Human-readable name (e.g. "Euro").
    let currencyName: String

    /// Flag emoji (e.g. "🇪🇺").
    let currencyFlag: String

    /// Amount of foreign currency held.
    var amount: Double

    /// The TRY exchange rate at the moment the entry was created.
    /// e.g. 38.50 means 1 EUR = 38.50 TRY.
    let purchaseRateToTRY: Double

    /// When the entry was added to the wallet.
    let dateAdded: Date

    // MARK: - Computed

    /// Original purchase value in TRY.
    var purchaseValueTRY: Double { amount * purchaseRateToTRY }
}
