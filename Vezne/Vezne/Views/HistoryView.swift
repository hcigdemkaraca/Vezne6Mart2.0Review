//
//  HistoryView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - History Mode

/// Toggles between fiat and crypto historical charts.
enum HistoryMode: String, CaseIterable, Identifiable {
    case fiat   = "Döviz"
    case crypto = "Kripto"
    var id: String { rawValue }
}

// MARK: - History View

/// Displays historical exchange rate data with a chart and stats.
/// A segmented picker at the top toggles between **Döviz** (fiat) and **Kripto** modes.
struct HistoryView: View {

    @Bindable var fiatViewModel: HistoryViewModel
    @Bindable var cryptoViewModel: CryptoHistoryViewModel

    @State private var mode: HistoryMode = .fiat

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Mode toggle
                    modeToggle

                    // Content for the selected mode
                    switch mode {
                    case .fiat:   fiatContent
                    case .crypto: cryptoContent
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .themeBackground()
            .navigationTitle("Geçmiş")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            switch mode {
                            case .fiat:   fiatViewModel.swapCurrencies()
                            case .crypto: cryptoViewModel.swapCryptos()
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .fontWeight(.medium)
                            .foregroundStyle(AppTheme.accent)
                    }
                }
            }
            // Load data for the active mode. Re-triggers whenever the
            // mode changes or the active ViewModel's parameters change.
            .task(id: activeTaskTrigger) {
                switch mode {
                case .fiat:   await fiatViewModel.loadHistoricalRates()
                case .crypto: await cryptoViewModel.loadHistory()
                }
            }
            // Fiat sheets
            .sheet(isPresented: $fiatViewModel.showBasePicker) {
                CurrencyListView(
                    selectedCurrency: fiatViewModel.baseCurrency,
                    onSelect: fiatViewModel.selectBaseCurrency
                )
            }
            .sheet(isPresented: $fiatViewModel.showTargetPicker) {
                CurrencyListView(
                    selectedCurrency: fiatViewModel.targetCurrency,
                    onSelect: fiatViewModel.selectTargetCurrency
                )
            }
            // Crypto sheets
            .sheet(isPresented: $cryptoViewModel.showBasePicker) {
                CryptoPickerView(
                    selected: cryptoViewModel.baseCrypto,
                    cryptos: CryptoData.all,
                    onSelect: cryptoViewModel.selectBaseCrypto
                )
            }
            .sheet(isPresented: $cryptoViewModel.showTargetPicker) {
                CryptoPickerView(
                    selected: cryptoViewModel.targetCrypto,
                    cryptos: CryptoData.all,
                    onSelect: cryptoViewModel.selectTargetCrypto
                )
            }
        }
    }

    // MARK: - Task Trigger

    /// A single trigger that changes whenever the mode switches
    /// or the active ViewModel's parameters (currencies, period) change.
    private var activeTaskTrigger: String {
        switch mode {
        case .fiat:   return "fiat-\(fiatViewModel.taskTrigger)"
        case .crypto: return "crypto-\(cryptoViewModel.taskTrigger)"
        }
    }

    // MARK: - Mode Toggle

    private var modeToggle: some View {
        HStack(spacing: 0) {
            ForEach(HistoryMode.allCases) { m in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { mode = m }
                } label: {
                    Text(m.rawValue)
                        .font(.subheadline)
                        .fontWeight(mode == m ? .bold : .medium)
                        .foregroundStyle(mode == m ? .white : AppTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            mode == m
                                ? AnyShapeStyle(AppTheme.accentGradient)
                                : AnyShapeStyle(Color.clear)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                .fill(AppTheme.cardBg)
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                        .strokeBorder(AppTheme.border, lineWidth: 0.5)
                }
        )
    }

    // MARK: - ═══════════════  FIAT CONTENT  ═══════════════

    @ViewBuilder
    private var fiatContent: some View {
        fiatCurrencySelectorsCard
        periodPicker(selected: $fiatViewModel.selectedPeriod)
        fiatChartSection

        if fiatViewModel.hasData {
            statsCard(
                low: fiatViewModel.formatRate(fiatViewModel.lowRate ?? 0),
                high: fiatViewModel.formatRate(fiatViewModel.highRate ?? 0),
                changeText: fiatViewModel.changeDisplayText,
                isPositive: fiatViewModel.isPositiveChange
            )
        }
    }

    private var fiatCurrencySelectorsCard: some View {
        VStack(spacing: 0) {
            fiatSelectorRow(
                currency: fiatViewModel.baseCurrency,
                action: { fiatViewModel.showBasePicker = true }
            )
            Divider()
                .background(AppTheme.divider)
                .padding(.leading, 56)
            fiatSelectorRow(
                currency: fiatViewModel.targetCurrency,
                action: { fiatViewModel.showTargetPicker = true }
            )
        }
        .themeCard(radius: AppTheme.radiusMd)
    }

    private func fiatSelectorRow(currency: Currency, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(currency.flag)
                    .font(.system(size: 30))
                VStack(alignment: .leading, spacing: 2) {
                    Text(currency.code)
                        .font(.headline).foregroundStyle(AppTheme.textPrimary)
                    Text(currency.name)
                        .font(.caption).foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(AppTheme.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var fiatChartSection: some View {
        if fiatViewModel.isLoading {
            ProgressView()
                .tint(AppTheme.accent)
                .frame(height: 220).frame(maxWidth: .infinity)
        } else if let error = fiatViewModel.errorMessage {
            chartErrorView(error)
        } else if fiatViewModel.hasData {
            chartCard(dataPoints: fiatViewModel.dataPoints)
        }
    }

    // MARK: - ═══════════════  CRYPTO CONTENT  ═══════════════

    @ViewBuilder
    private var cryptoContent: some View {
        cryptoSelectorsCard
        periodPicker(selected: $cryptoViewModel.selectedPeriod)
        cryptoChartSection

        if cryptoViewModel.hasData {
            statsCard(
                low: cryptoViewModel.formatRate(cryptoViewModel.lowRate ?? 0),
                high: cryptoViewModel.formatRate(cryptoViewModel.highRate ?? 0),
                changeText: cryptoViewModel.changeDisplayText,
                isPositive: cryptoViewModel.isPositiveChange
            )
        }
    }

    private var cryptoSelectorsCard: some View {
        VStack(spacing: 0) {
            cryptoSelectorRow(
                crypto: cryptoViewModel.baseCrypto,
                action: { cryptoViewModel.showBasePicker = true }
            )
            Divider()
                .background(AppTheme.divider)
                .padding(.leading, 56)
            cryptoSelectorRow(
                crypto: cryptoViewModel.targetCrypto,
                action: { cryptoViewModel.showTargetPicker = true }
            )
        }
        .themeCard(radius: AppTheme.radiusMd)
    }

    private func cryptoSelectorRow(crypto: CryptoCurrency, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                CryptoIconView(crypto: crypto)
                VStack(alignment: .leading, spacing: 2) {
                    Text(crypto.symbol)
                        .font(.headline).foregroundStyle(AppTheme.textPrimary)
                    Text(crypto.name)
                        .font(.caption).foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(AppTheme.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var cryptoChartSection: some View {
        if cryptoViewModel.isLoading {
            ProgressView()
                .tint(AppTheme.accent)
                .frame(height: 220).frame(maxWidth: .infinity)
        } else if let error = cryptoViewModel.errorMessage {
            chartErrorView(error)
        } else if cryptoViewModel.hasData {
            chartCard(dataPoints: cryptoViewModel.dataPoints)
        }
    }

    // MARK: - ═══════════════  SHARED COMPONENTS  ═══════════════

    /// Reusable period picker bound to any `TimePeriod` binding.
    private func periodPicker(selected: Binding<TimePeriod>) -> some View {
        HStack(spacing: 0) {
            ForEach(TimePeriod.allCases) { period in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selected.wrappedValue = period
                    }
                } label: {
                    Text(period.displayName)
                        .font(.subheadline)
                        .fontWeight(selected.wrappedValue == period ? .bold : .regular)
                        .foregroundStyle(
                            selected.wrappedValue == period
                                ? AppTheme.accent
                                : AppTheme.textSecondary
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            selected.wrappedValue == period
                                ? AppTheme.accent.opacity(0.12)
                                : Color.clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                .fill(AppTheme.cardBg)
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                        .strokeBorder(AppTheme.border, lineWidth: 0.5)
                }
        )
    }

    /// Wraps `RateChartView` in a styled card.
    private func chartCard(dataPoints: [RateDataPoint]) -> some View {
        RateChartView(dataPoints: dataPoints)
            .padding()
            .themeCard(radius: AppTheme.radiusMd)
    }

    /// Error placeholder for the chart area.
    private func chartErrorView(_ message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title2).foregroundStyle(AppTheme.textSecondary)
            Text(message)
                .font(.caption).foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 220).frame(maxWidth: .infinity)
    }

    /// Reusable stats card: Low, High, Change.
    private func statsCard(
        low: String,
        high: String,
        changeText: String,
        isPositive: Bool
    ) -> some View {
        VStack(spacing: 0) {
            statRow(title: "Düşük", value: low, valueColor: AppTheme.textPrimary)
            Divider().background(AppTheme.divider).padding(.leading, 16)
            statRow(title: "Yüksek", value: high, valueColor: AppTheme.textPrimary)
            Divider().background(AppTheme.divider).padding(.leading, 16)

            HStack {
                Text("Değişim")
                    .font(.subheadline).foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Text(changeText)
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundStyle(isPositive ? AppTheme.positive : AppTheme.negative)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .themeCard(radius: AppTheme.radiusMd)
    }

    private func statRow(title: String, value: String, valueColor: Color) -> some View {
        HStack {
            Text(title)
                .font(.subheadline).foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline).fontWeight(.medium).foregroundStyle(valueColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
