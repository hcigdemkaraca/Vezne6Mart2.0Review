//
//  CurrencyListView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Currency List View

/// A searchable sheet that lets the user pick a currency.
struct CurrencyListView: View {

    // MARK: - Properties

    let selectedCurrency: Currency
    let onSelect: (Currency) -> Void

    // MARK: - Local State

    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""

    // MARK: - Computed

    private var filteredCurrencies: [Currency] {
        guard !searchText.isEmpty else { return CurrencyData.all }
        let query = searchText.lowercased()
        return CurrencyData.all.filter { currency in
            currency.code.lowercased().contains(query)
            || currency.name.lowercased().contains(query)
        }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            List(filteredCurrencies) { currency in
                Button {
                    onSelect(currency)
                    dismiss()
                } label: {
                    currencyRow(currency)
                }
                .listRowBackground(
                    currency == selectedCurrency
                        ? AppTheme.accent.opacity(0.1)
                        : AppTheme.cardBg
                )
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .themeBackground()
            .listRowSeparatorTint(AppTheme.divider)
            .searchable(text: $searchText, prompt: "İsim veya kod ile arayın")
            .navigationTitle("Para Birimi Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Tamam") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Row

    @ViewBuilder
    private func currencyRow(_ currency: Currency) -> some View {
        HStack(spacing: 14) {
            Text(currency.flag)
                .font(.system(size: 32))

            VStack(alignment: .leading, spacing: 2) {
                Text(currency.code)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                Text(currency.name)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            if currency == selectedCurrency {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AppTheme.accent)
                    .font(.title3)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
