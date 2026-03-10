//
//  CryptoPickerView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Crypto Picker View

/// A searchable sheet for selecting a cryptocurrency.
struct CryptoPickerView: View {

    let selected: CryptoCurrency?
    let cryptos: [CryptoCurrency]
    let onSelect: (CryptoCurrency) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""

    private var filtered: [CryptoCurrency] {
        guard !searchText.isEmpty else { return cryptos }
        let query = searchText.lowercased()
        return cryptos.filter {
            $0.symbol.lowercased().contains(query)
            || $0.name.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { crypto in
                Button {
                    onSelect(crypto)
                    dismiss()
                } label: {
                    row(for: crypto)
                }
                .listRowBackground(
                    crypto == selected
                        ? AppTheme.accent.opacity(0.1)
                        : AppTheme.cardBg
                )
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .themeBackground()
            .listRowSeparatorTint(AppTheme.divider)
            .searchable(text: $searchText, prompt: "İsim veya sembol ile arayın")
            .navigationTitle("Kripto Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Tamam") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    @ViewBuilder
    private func row(for crypto: CryptoCurrency) -> some View {
        HStack(spacing: 14) {
            CryptoIconView(crypto: crypto)

            VStack(alignment: .leading, spacing: 2) {
                Text(crypto.symbol)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                Text(crypto.name)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            if crypto == selected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AppTheme.accent)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

// MARK: - Crypto Icon View

/// A small coloured circle with the crypto's icon letter inside.
/// Enhanced with a subtle glow effect for dark mode.
struct CryptoIconView: View {
    let crypto: CryptoCurrency

    var body: some View {
        ZStack {
            Circle()
                .fill(crypto.color.gradient)
                .frame(width: 36, height: 36)
                .shadow(color: crypto.color.opacity(0.35), radius: 6, y: 2)

            Text(crypto.iconLetter)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}
