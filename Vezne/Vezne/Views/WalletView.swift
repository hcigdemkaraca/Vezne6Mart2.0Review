//
//  WalletView.swift
//  DovizDonusturApp
//

import SwiftUI
import UIKit

// MARK: - Wallet View

/// Displays the user's foreign-currency portfolio with live TRY valuations.
/// Rates auto-refresh every 60 seconds and animate on change.
struct WalletView: View {

    @Bindable var viewModel: WalletViewModel
    @State private var isEditing = false
    @State private var sellAmountText = ""
    @State private var sellTargetEntry: WalletEntry?
    @State private var sellErrorMessage: String?

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.hasEntries {
                        portfolioHeader
                        holdingsList
                    } else {
                        emptyState
                    }

                    // "Add Metal" Button – always visible
                    addMetalButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
                // Animate all value changes when rates refresh
                .animation(.easeInOut(duration: 0.4), value: viewModel.rateRefreshToken)
            }
            .refreshable {
                await viewModel.loadRates()
            }
            .themeBackground()
            .navigationTitle("Cüzdan")
            .toolbar { toolbarContent }
            .sheet(isPresented: $viewModel.showAddMetalSheet) {
                AddMetalSheet(walletViewModel: viewModel)
            }
            .sheet(item: $sellTargetEntry, onDismiss: resetSellState) { entry in
                sellSheet(entry: entry)
                    .presentationDetents([.height(320)])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
            }
            .alert("Satış Hatası", isPresented: showSellErrorAlert) {
                Button("Tamam", role: .cancel) { sellErrorMessage = nil }
            } message: {
                Text(sellErrorMessage ?? "")
            }
            // Initial load + auto-refresh every 60 seconds
            .task {
                await viewModel.loadRates()
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(60))
                    guard !Task.isCancelled else { break }
                    await viewModel.loadRates()
                }
            }
        }
    }

    // MARK: - Portfolio Header

    private var portfolioHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Toplam Portföy Değeri")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))

            Text(viewModel.formatTRY(viewModel.totalCurrentValueTRY))
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())

            if viewModel.hasRates {
                HStack(spacing: 6) {
                    Image(systemName: viewModel.isPositiveTotal
                          ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption.weight(.bold))

                    let sign = viewModel.totalGainLoss >= 0 ? "+" : ""
                    Text("\(sign)\(viewModel.formatTRY(viewModel.totalGainLoss))  (\(String(format: "%+.2f", viewModel.totalGainLossPercent))%)")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(viewModel.isPositiveTotal ? AppTheme.positive : AppTheme.negative)
            }

            if let date = viewModel.lastUpdated {
                HStack(spacing: 4) {
                    Circle()
                        .fill(viewModel.isOfflineMode ? AppTheme.warning : AppTheme.positive)
                        .frame(width: 6, height: 6)
                    Text("\(viewModel.isOfflineMode ? "Önbellek" : "Canlı") · Son güncelleme: \(date, style: .relative)")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.45))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: AppTheme.radiusXl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.accent.opacity(0.7),
                            AppTheme.accentPurple.opacity(0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.radiusXl, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
                }
        }
    }

    // MARK: - Holdings List

    private var holdingsList: some View {
        VStack(spacing: 0) {
            // Section header
            HStack {
                Text("Varlıklarım")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Button(isEditing ? "Tamam" : "Düzenle") {
                    withAnimation(.easeInOut) { isEditing.toggle() }
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.accent)
            }
            .padding(.horizontal, 2)
            .padding(.bottom, 12)

            VStack(spacing: 0) {
                ForEach(Array(viewModel.entries.enumerated()), id: \.element.id) { index, entry in
                    entryRow(entry)

                    if index < viewModel.entries.count - 1 {
                        Divider()
                            .background(AppTheme.divider)
                            .padding(.leading, 56)
                    }
                }
            }
            .padding(.vertical, 4)
            .themeCard(radius: AppTheme.radiusMd)
        }
    }

    // MARK: - Entry Row

    private func entryRow(_ entry: WalletEntry) -> some View {
        let pct = viewModel.gainLossPercent(for: entry)
        let isPositive = pct >= 0
        let gl = viewModel.gainLossTRY(for: entry)
        let isMetal = viewModel.isMetal(entry)
        let valueColumnWidth: CGFloat = isEditing ? 100 : 108
        let actionColumnWidth: CGFloat = isEditing ? 42 : 0

        return HStack(spacing: 10) {
            // Icon – metal emoji or currency flag
            if isMetal {
                ZStack {
                    Circle()
                        .fill(metalGradient(for: entry.currencyCode))
                        .frame(width: 42, height: 42)
                    Text(entry.currencyFlag)
                        .font(.system(size: 22))
                }
            } else {
                Text(entry.currencyFlag)
                    .font(.system(size: 36))
            }

            // Info
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(isMetal ? entry.currencyName : entry.currencyCode)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                        .layoutPriority(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if !isMetal {
                    Text(entry.currencyName)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(1)
                }

                if !isEditing {
                    Text("Alım: \(entry.dateAdded, format: .dateTime.day().month().year())")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.textTertiary)
                        .lineLimit(1)
                }

                Text(viewModel.amountLabel(for: entry))
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textTertiary)
                    .lineLimit(isMetal ? 2 : 1)
            }
            .frame(minWidth: 120, maxWidth: .infinity, alignment: .leading)

            Spacer()

            // Values
            VStack(alignment: .trailing, spacing: 4) {
                // Current TRY value
                Text(viewModel.formatTRY(viewModel.currentValueTRY(for: entry)))
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(AppTheme.textPrimary)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                // Gain/loss percentage
                HStack(spacing: 3) {
                    Image(systemName: isPositive ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 9, weight: .bold))
                    Text(String(format: "%+.2f%%", pct))
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .lineLimit(1)
                }
                .foregroundStyle(isPositive ? AppTheme.positive : AppTheme.negative)

                // Gain/loss in TRY
                let glSign = gl >= 0 ? "+" : ""
                Text("\(glSign)\(viewModel.formatTRY(gl))")
                    .font(.caption2.weight(.medium).monospacedDigit())
                    .foregroundStyle(isPositive ? AppTheme.positive.opacity(0.7) : AppTheme.negative.opacity(0.7))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                // Purchase vs current rate (hidden in edit mode to prevent overflow)
                if !isEditing, let currentRate = viewModel.currentRate(for: entry) {
                    let unit = viewModel.rateUnit(for: entry)
                    Text("Alım kuru: \(viewModel.formatRate(entry.purchaseRateToTRY)) → \(viewModel.formatRate(currentRate)) \(unit)")
                        .font(.system(size: 9))
                        .foregroundStyle(AppTheme.textTertiary)
                        .multilineTextAlignment(.trailing)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .frame(width: valueColumnWidth, alignment: .trailing)

            // Action buttons in edit mode
            if isEditing {
                VStack(spacing: 8) {
                    Button {
                        sellTargetEntry = entry
                        sellAmountText = ""
                    } label: {
                        Text("Sat")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .frame(width: 40, height: 22)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [AppTheme.accent, AppTheme.positive],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        withAnimation(.easeInOut) {
                            if let idx = viewModel.entries.firstIndex(where: { $0.id == entry.id }) {
                                viewModel.removeEntries(at: IndexSet(integer: idx))
                            }
                        }
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(Circle().fill(AppTheme.negative))
                    }
                    .buttonStyle(.plain)
                }
                .frame(width: actionColumnWidth)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
    }

    // MARK: - Sell Flow

    @ViewBuilder
    private func sellSheet(entry: WalletEntry) -> some View {
        let total = viewModel.totalAmount(for: entry.currencyCode)

        VStack(alignment: .leading, spacing: 14) {
            Text("Miktar Sat")
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)

            Text("Para birimi: \(entry.currencyCode)\nToplam mevcut: \(viewModel.formatAmount(total))\nÖnce eski alımlarından düşer.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .lineSpacing(2)

            NumericAmountTextField(text: sellAmountBinding, placeholder: "Satılacak miktar")
                .frame(height: 44)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.6)
                        )
                )

            HStack(spacing: 10) {
                Button("İptal", role: .cancel) {
                    resetSellState()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.white.opacity(0.08)))

                Button("Sat", role: .destructive) {
                    performSell(for: entry)
                    if sellErrorMessage == nil {
                        resetSellState()
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Capsule().fill(AppTheme.negative.opacity(0.18)))
            }
            .buttonStyle(.plain)
            .font(.headline.weight(.semibold))
        }
        .padding(20)
        .themeBackground()
    }

    private var sellAmountBinding: Binding<String> {
        Binding(
            get: { sellAmountText },
            set: { sellAmountText = sanitizeSellAmountInput($0) }
        )
    }

    private func sanitizeSellAmountInput(_ raw: String) -> String {
        var result = ""
        var hasSeparator = false

        for char in raw {
            if char.isNumber {
                result.append(char)
                continue
            }

            if (char == "," || char == "."), !hasSeparator {
                if result.isEmpty { result = "0" }
                result.append(",")
                hasSeparator = true
            }
        }

        return result
    }

    private func performSell(for entry: WalletEntry) {
        let normalized = sellAmountText.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(normalized), amount > 0 else {
            sellErrorMessage = "Geçerli bir satış miktarı girin."
            return
        }

        let available = viewModel.totalAmount(for: entry.currencyCode)
        guard amount <= available else {
            sellErrorMessage = "Satmak istediğin miktar, elindeki miktardan fazla olamaz."
            return
        }

        let success = viewModel.sellAmountFIFO(currencyCode: entry.currencyCode, amount: amount)
        if !success {
            sellErrorMessage = "Satış işlemi tamamlanamadı. Lütfen tekrar deneyin."
        }

        if success {
            resetSellState()
        }
    }

    private func resetSellState() {
        sellAmountText = ""
        sellTargetEntry = nil
    }

    private var showSellErrorAlert: Binding<Bool> {
        Binding(
            get: { sellErrorMessage != nil },
            set: { if !$0 { sellErrorMessage = nil } }
        )
    }

    /// Returns a subtle gradient for metal entry icons.
    private func metalGradient(for code: String) -> LinearGradient {
        switch code {
        case "XAU", "XAU_CEYREK", "XAU_YARIM", "XAU_TAM", "XAU_KULCE", "XAU_CUMHURIYET":
            return LinearGradient(
                colors: [Color(hex: "FFD700").opacity(0.7), Color(hex: "B8860B").opacity(0.5)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case "XAG":
            return LinearGradient(
                colors: [Color(hex: "C0C0C0").opacity(0.6), Color(hex: "808080").opacity(0.4)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case "XPT":
            return LinearGradient(
                colors: [Color(hex: "E5E4E2").opacity(0.5), Color(hex: "A9A9A9").opacity(0.3)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        default:
            return LinearGradient(
                colors: [Color(hex: "CED0CE").opacity(0.5), Color(hex: "808080").opacity(0.3)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
    }

    // MARK: - Add Metal Button

    private var addMetalButton: some View {
        Button {
            viewModel.showAddMetalSheet = true
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(AppTheme.gold.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: "plus")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AppTheme.gold)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Değerli Maden Ekle")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("Altın, Gümüş, Platin, Paladyum")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.textTertiary)
                }

                Spacer()

                HStack(spacing: 4) {
                    Text("🥇🥈")
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                    .fill(AppTheme.cardBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .strokeBorder(AppTheme.gold.opacity(0.2), lineWidth: 0.5)
                    }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "wallet.pass")
                .font(.system(size: 52))
                .foregroundStyle(
                    LinearGradient(
                        colors: [AppTheme.accent.opacity(0.5), AppTheme.accentPurple.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Cüzdanınız Boş")
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            Text("Çevirici ekranından döviz ekleyerek\nveya aşağıdan değerli maden ekleyerek\nportföyünüzü oluşturmaya başlayın.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                Task { await viewModel.loadRates() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .fontWeight(.medium)
                    .foregroundStyle(AppTheme.accent)
                    .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                    .animation(
                        viewModel.isLoading
                            ? .linear(duration: 1).repeatForever(autoreverses: false)
                            : .default,
                        value: viewModel.isLoading
                    )
            }
            .disabled(viewModel.isLoading)
        }
    }
}

private struct NumericAmountTextField: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String

    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField(frame: .zero)
        textField.delegate = context.coordinator
        textField.placeholder = placeholder
        textField.keyboardType = .decimalPad
        textField.textColor = .white
        textField.tintColor = UIColor(Color(hex: "00D2FF"))
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.45)]
        )
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        textField.returnKeyType = .done
        textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String

        init(text: Binding<String>) {
            _text = text
        }

        func textField(
            _ textField: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString string: String
        ) -> Bool {
            let current = textField.text ?? ""
            guard let swiftRange = Range(range, in: current) else { return false }
            let updated = current.replacingCharacters(in: swiftRange, with: string)
            let sanitized = Self.sanitize(updated)

            textField.text = sanitized
            text = sanitized
            return false
        }

        private static func sanitize(_ raw: String) -> String {
            var result = ""
            var hasSeparator = false

            for char in raw {
                if char.isNumber {
                    result.append(char)
                    continue
                }

                if (char == "," || char == "."), !hasSeparator {
                    if result.isEmpty { result = "0" }
                    result.append(",")
                    hasSeparator = true
                }
            }

            return result
        }
    }
}
