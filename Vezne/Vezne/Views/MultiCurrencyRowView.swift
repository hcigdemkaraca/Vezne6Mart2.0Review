//
//  MultiCurrencyRowView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Multi Currency Row View

/// A single row in the multi-currency converter list showing
/// the target currency, its converted amount, and the unit rate.
struct MultiCurrencyRowView: View {

    let currency: Currency
    let convertedAmount: String
    let rateText: String

    var body: some View {
        HStack(spacing: 14) {
            // Flag
            Text(currency.flag)
                .font(.system(size: 32))

            // Currency info
            VStack(alignment: .leading, spacing: 2) {
                Text(currency.code)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                Text(currency.name)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            // Converted value + rate
            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    Text(currency.code)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(convertedAmount)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(AppTheme.textPrimary)
                }

                Text(rateText)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textTertiary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}
