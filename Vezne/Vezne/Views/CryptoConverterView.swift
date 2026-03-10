//
//  CryptoConverterView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Crypto Converter View

/// Shows one base cryptocurrency converted into many targets at once (Kripto tab).
struct CryptoConverterView: View {

    @Bindable var viewModel: CryptoConverterViewModel
    @State private var isEditing = false

    var body: some View {
        NavigationStack {
            List {
                // MARK: Base Crypto Section
                Section {
                    baseCryptoRow
                        .listRowBackground(AppTheme.cardBgElevated)
                }

                // MARK: Target Cryptos
                Section {
                    ForEach(viewModel.filteredCryptos) { crypto in
                        targetCryptoRow(for: crypto)
                    }
                    .onDelete { offsets in
                        viewModel.removeCryptos(at: offsets)
                    }
                    .onMove { source, destination in
                        viewModel.moveCryptos(from: source, to: destination)
                    }
                    .listRowBackground(AppTheme.cardBg)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .themeBackground()
            .listRowSeparatorTint(AppTheme.divider)
            .searchable(text: $viewModel.searchText, prompt: "Arayın")
            .navigationTitle("Dönüştürücü")
            .environment(\.editMode, .constant(isEditing ? .active : .inactive))
            .toolbar { toolbarContent }
            .task { await viewModel.loadPrices() }
            .sheet(isPresented: $viewModel.showAddSheet) {
                CryptoPickerView(
                    selected: nil,
                    cryptos: viewModel.availableCryptos,
                    onSelect: viewModel.addCrypto
                )
            }
            .sheet(isPresented: $viewModel.showBasePicker) {
                CryptoPickerView(
                    selected: viewModel.baseCrypto,
                    cryptos: CryptoData.all,
                    onSelect: viewModel.selectBaseCrypto
                )
            }
            .overlay {
                if viewModel.isLoading && !viewModel.hasPrices {
                    ProgressView("Kripto fiyatları yükleniyor…")
                        .tint(AppTheme.accent)
                }
            }
        }
    }

    // MARK: - Base Crypto Row

    private var baseCryptoRow: some View {
        HStack(spacing: 14) {
            Button {
                viewModel.showBasePicker = true
            } label: {
                HStack(spacing: 10) {
                    CryptoIconView(crypto: viewModel.baseCrypto)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.baseCrypto.symbol)
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(viewModel.baseCrypto.name)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                    }

                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 4) {
                Text(viewModel.baseCrypto.symbol)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)

                TextField("1", text: $viewModel.baseAmountText)
                    .font(.headline.monospacedDigit())
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .foregroundStyle(AppTheme.textPrimary)
                    .frame(maxWidth: 100)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Target Crypto Row

    private func targetCryptoRow(for crypto: CryptoCurrency) -> some View {
        HStack(spacing: 14) {
            CryptoIconView(crypto: crypto)

            VStack(alignment: .leading, spacing: 2) {
                Text(crypto.symbol)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                Text(crypto.name)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    Text(crypto.symbol)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(viewModel.convertedAmount(for: crypto))
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(AppTheme.textPrimary)
                }

                Text(viewModel.rateText(for: crypto))
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textTertiary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(isEditing ? "Tamam" : "Düzenle") {
                withAnimation { isEditing.toggle() }
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                viewModel.showAddSheet = true
            } label: {
                Image(systemName: "plus")
            }
        }
    }
}
