//
//  CurrencyRowView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Currency Row View

/// A reusable row displaying a flag, currency code, and an editable amount field.
/// Used for both the base and target currency in the converter card.
struct CurrencyRowView: View {

    // MARK: - Properties

    let currency: Currency
    @Binding var amountText: String
    let isActive: Bool
    let onCurrencyTap: () -> Void

    // MARK: - Body

    var body: some View {
        HStack(spacing: 12) {
            // MARK: Currency Selector
            Button(action: onCurrencyTap) {
                HStack(spacing: 10) {
                    Text(currency.flag)
                        .font(.system(size: 36))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(currency.code)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.textPrimary)

                        Text(currency.name)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    }

                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            // MARK: Amount Field
            TextField("0", text: $amountText)
                .font(.title2.monospacedDigit())
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .foregroundStyle(isActive ? AppTheme.textPrimary : AppTheme.textSecondary)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .frame(minWidth: 120)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isActive ? AppTheme.accent.opacity(0.08) : Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(
                            isActive ? AppTheme.accent.opacity(0.35) : Color.clear,
                            lineWidth: 1.5
                        )
                )
                .animation(.easeInOut(duration: 0.2), value: isActive)
        }
        .padding(.vertical, 8)
    }
}
