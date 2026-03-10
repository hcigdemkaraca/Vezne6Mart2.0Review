//
//  MultiConverterView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Multi Converter View

/// Shows one base currency converted into many targets at once (Tab 2).
struct MultiConverterView: View {

    @Bindable var viewModel: MultiConverterViewModel
    @State private var isEditing = false
    @State private var showTrendView = false
    @State private var trendViewModel = CurrencyTrendViewModel()

    var body: some View {
        NavigationStack {
            List {
                // MARK: Base Currency Header
                Section {
                    baseRow
                        .listRowBackground(AppTheme.cardBgElevated)
                }

                // MARK: Target Currencies
                Section {
                    ForEach(viewModel.filteredCurrencies) { currency in
                        MultiCurrencyRowView(
                            currency: currency,
                            convertedAmount: viewModel.convertedAmount(for: currency),
                            rateText: viewModel.rateText(for: currency)
                        )
                    }
                    .onDelete { offsets in
                        viewModel.removeCurrencies(at: offsets)
                    }
                    .onMove { source, destination in
                        viewModel.moveCurrencies(from: source, to: destination)
                    }
                    .listRowBackground(AppTheme.cardBg)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .themeBackground()
            .listRowSeparatorTint(AppTheme.divider)
            .searchable(text: $viewModel.searchText, prompt: "Arayın")
            .navigationTitle("Kurlar")
            .environment(\.editMode, .constant(isEditing ? .active : .inactive))
            .toolbar { toolbarContent }
            .task { await viewModel.loadRates() }
            .sheet(isPresented: $viewModel.showAddSheet) {
                addCurrencySheet
            }
            .sheet(isPresented: $viewModel.showBasePicker) {
                CurrencyListView(
                    selectedCurrency: viewModel.baseCurrency,
                    onSelect: viewModel.selectBaseCurrency
                )
            }
            .navigationDestination(isPresented: $showTrendView) {
                CurrencyTrendView(viewModel: trendViewModel)
            }
        }
    }

    // MARK: - Base Row

    private var baseRow: some View {
        HStack(spacing: 14) {
            Button {
                viewModel.showBasePicker = true
            } label: {
                HStack(spacing: 10) {
                    Text(viewModel.baseCurrency.flag)
                        .font(.system(size: 32))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.baseCurrency.code)
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(viewModel.baseCurrency.name)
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
                Text(viewModel.baseCurrency.code)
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

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(isEditing ? "Tamam" : "Düzenle") {
                withAnimation { isEditing.toggle() }
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            HStack(spacing: 14) {
                Button {
                    trendViewModel.syncCurrencyIfNeeded(viewModel.baseCurrency)
                    showTrendView = true
                } label: {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                }

                Button {
                    viewModel.showAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }

    // MARK: - Add Currency Sheet

    private var addCurrencySheet: some View {
        CurrencyListView(
            selectedCurrency: Currency(code: "", name: "", flag: ""),
            onSelect: viewModel.addCurrency
        )
    }
}
