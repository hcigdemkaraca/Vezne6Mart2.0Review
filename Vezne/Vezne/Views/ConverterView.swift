//
//  ConverterView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Converter View

/// The main 1-to-1 currency converter screen (Tab 1).
struct ConverterView: View {

    // MARK: - Properties

    @Bindable var viewModel: ConverterViewModel
    @Bindable var walletViewModel: WalletViewModel

    // MARK: - Local State

    @FocusState private var focusedField: ActiveField?
    @State private var swapRotation: Double = 0
    @State private var showAddToWalletSheet = false
    @State private var showAddedToast = false
    @State private var useManualPurchaseInfo = false
    @State private var manualPurchaseDate: Date = .now
    @State private var manualPurchaseRateText: String = ""

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    converterCard
                    addToWalletButton
                    rateInfoSection
                    metalRatesSection
                    statusSection
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .contentShape(Rectangle())
            .onTapGesture { focusedField = nil }
            .themeBackground()
            .navigationTitle("Vezne")
            .toolbar { toolbarContent }
            .task { await viewModel.loadRates() }
            .sheet(isPresented: $viewModel.showBaseCurrencyPicker) {
                CurrencyListView(
                    selectedCurrency: viewModel.baseCurrency,
                    onSelect: viewModel.selectBaseCurrency
                )
            }
            .sheet(isPresented: $viewModel.showTargetCurrencyPicker) {
                CurrencyListView(
                    selectedCurrency: viewModel.targetCurrency,
                    onSelect: viewModel.selectTargetCurrency
                )
            }
            .onChange(of: focusedField) { _, newField in
                if let field = newField {
                    viewModel.activeField = field
                }
            }
            .sheet(isPresented: $showAddToWalletSheet) {
                addToWalletSheet
            }
            // Success toast overlay
            .overlay(alignment: .top) {
                if showAddedToast {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Cüzdana eklendi!")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(AppTheme.positive)
                            .shadow(color: AppTheme.positive.opacity(0.3), radius: 8, y: 4)
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 8)
                }
            }
        }
    }

    // MARK: - Converter Card

    private var converterCard: some View {
        VStack(spacing: 0) {
            CurrencyRowView(
                currency: viewModel.baseCurrency,
                amountText: $viewModel.baseAmountText,
                isActive: viewModel.activeField == .base,
                onCurrencyTap: { viewModel.showBaseCurrencyPicker = true }
            )
            .focused($focusedField, equals: .base)
            .onChange(of: viewModel.baseAmountText) { _, _ in
                viewModel.baseAmountChanged()
            }

            swapDivider

            CurrencyRowView(
                currency: viewModel.targetCurrency,
                amountText: $viewModel.targetAmountText,
                isActive: viewModel.activeField == .target,
                onCurrencyTap: { viewModel.showTargetCurrencyPicker = true }
            )
            .focused($focusedField, equals: .target)
            .onChange(of: viewModel.targetAmountText) { _, _ in
                viewModel.targetAmountChanged()
            }
        }
        .padding()
        .themeCard(radius: AppTheme.radiusXl)
    }

    // MARK: - Swap Divider

    private var swapDivider: some View {
        HStack(spacing: 16) {
            Rectangle()
                .fill(AppTheme.divider)
                .frame(height: 1)

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                    swapRotation += 180
                    viewModel.swapCurrencies()
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        Circle()
                            .fill(AppTheme.accentGradient)
                            .shadow(color: AppTheme.accentGlow, radius: 10, y: 3)
                    )
                    .rotationEffect(.degrees(swapRotation))
            }
            .buttonStyle(.plain)

            Rectangle()
                .fill(AppTheme.divider)
                .frame(height: 1)
        }
        .padding(.vertical, 4)
    }

    // MARK: - Add to Wallet Button

    @ViewBuilder
    private var addToWalletButton: some View {
        if viewModel.hasRates,
           let amount = viewModel.parsedBaseAmount,
           amount > 0 {
            Button {
                prepareAddToWalletSheet()
                showAddToWalletSheet = true
                HapticManager.lightImpact()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "wallet.pass")
                        .font(.subheadline.weight(.semibold))
                    Text("Cüzdana Ekle")
                        .font(.subheadline.weight(.bold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.white)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                        .fill(AppTheme.accentGradient)
                        .shadow(color: AppTheme.accentGlow, radius: 8, y: 3)
                )
            }
            .buttonStyle(.plain)
            .transition(.opacity)
        }
    }

    // MARK: - Wallet Logic

    private var addToWalletSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let amount = viewModel.parsedBaseAmount,
                       let liveRate = viewModel.baseCurrencyRateToTRY {
                        VStack(alignment: .center, spacing: 6) {
                            Text("Eklenecek Varlık")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppTheme.textSecondary)
                            Text("\(String(format: "%.2f", amount)) \(viewModel.baseCurrency.code)")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            Text("Güncel kur: 1 \(viewModel.baseCurrency.code) = \(String(format: "%.4f", liveRate)) TRY")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: 260, alignment: .center)
                        .padding(14)
                        .themeCard(radius: AppTheme.radiusMd)
                        .frame(maxWidth: .infinity, alignment: .center)
                    }

                    Toggle("Alım tarihini ve kurunu manuel gir", isOn: $useManualPurchaseInfo)
                        .tint(AppTheme.accent)
                        .font(.subheadline.weight(.semibold))

                    if useManualPurchaseInfo {
                        VStack(alignment: .leading, spacing: 12) {
                            DatePicker(
                                "Alım Tarihi",
                                selection: $manualPurchaseDate,
                                in: ...Date.now,
                                displayedComponents: [.date]
                            )
                            .datePickerStyle(.compact)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Alım Kuru (TRY)")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(AppTheme.textSecondary)
                                TextField("Örn: 40,1250", text: manualPurchaseRateBinding)
                                    .keyboardType(.decimalPad)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(Color.white.opacity(0.08))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                                            )
                                    )
                            }
                        }
                        .padding(14)
                        .themeCard(radius: AppTheme.radiusMd)
                    }
                }
                .padding()
            }
            .themeBackground()
            .navigationTitle("Cüzdana Ekle")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { showAddToWalletSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ekle") { performAddToWallet() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var manualPurchaseRateBinding: Binding<String> {
        Binding(
            get: { manualPurchaseRateText },
            set: { manualPurchaseRateText = sanitizeRateInput($0) }
        )
    }

    private func sanitizeRateInput(_ raw: String) -> String {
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

    private func prepareAddToWalletSheet() {
        useManualPurchaseInfo = false
        manualPurchaseDate = .now
        if let liveRate = viewModel.baseCurrencyRateToTRY {
            manualPurchaseRateText = String(format: "%.4f", liveRate).replacingOccurrences(of: ".", with: ",")
        } else {
            manualPurchaseRateText = ""
        }
    }

    private func performAddToWallet() {
        guard let amount = viewModel.parsedBaseAmount, amount > 0,
              let rate = viewModel.baseCurrencyRateToTRY, rate > 0
        else { return }

        let effectiveRate: Double
        let effectiveDate: Date

        if useManualPurchaseInfo {
            let normalized = manualPurchaseRateText.replacingOccurrences(of: ",", with: ".")
            guard let enteredRate = Double(normalized), enteredRate > 0 else { return }
            effectiveRate = enteredRate
            effectiveDate = manualPurchaseDate
        } else {
            effectiveRate = rate
            effectiveDate = .now
        }

        walletViewModel.addEntry(
            currency: viewModel.baseCurrency,
            amount: amount,
            rateToTRY: effectiveRate,
            purchaseDate: effectiveDate
        )

        showAddToWalletSheet = false
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showAddedToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.easeOut) { showAddedToast = false }
        }
    }

    // MARK: - Rate Info

    @ViewBuilder
    private var rateInfoSection: some View {
        if viewModel.hasRates {
            Text(viewModel.rateDisplayText)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(AppTheme.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
                        )
                )
                .transition(.opacity)
        }

        if viewModel.isLoading {
            ProgressView("Güncel kurlar alınıyor…")
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
                .tint(AppTheme.accent)
                .padding(.top, 4)
        }

        if let error = viewModel.errorMessage {
            errorBanner(error)
        }
    }

    // MARK: - Metal Rates

    @ViewBuilder
    private var metalRatesSection: some View {
        if viewModel.hasMetalPrices {
            VStack(spacing: 14) {
                // Header
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundStyle(AppTheme.gold)
                    Text("Değerli Madenler")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                    Spacer()
                }

                // Metal rows
                VStack(spacing: 0) {
                    ForEach(Array(MetalData.all.enumerated()), id: \.element.id) { index, metal in
                        VStack(spacing: 0) {
                            metalRow(metal)

                            if metal.code == "XAU",
                               let quarter = viewModel.quarterGoldPriceTRY,
                               let half = viewModel.halfGoldPriceTRY,
                               let full = viewModel.fullGoldPriceTRY,
                               let bullion = viewModel.bullionGoldPriceTRY,
                               let republic = viewModel.republicGoldPriceTRY {
                                goldCoinTypesInlineRow(
                                    quarter: quarter,
                                    half: half,
                                    full: full,
                                    bullion: bullion,
                                    republic: republic
                                )
                            }
                        }

                        if index < MetalData.all.count - 1 {
                            Divider()
                                .background(AppTheme.divider)
                                .padding(.leading, 52)
                        }
                    }
                }
                .padding(.vertical, 4)
                .background {
                    RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                        .fill(AppTheme.cardBg)
                        .overlay {
                            RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                                .strokeBorder(AppTheme.border, lineWidth: 0.5)
                        }
                }
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    private func goldCoinTypesInlineRow(
        quarter: Double,
        half: Double,
        full: Double,
        bullion: Double,
        republic: Double
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "medal.fill")
                    .font(.caption)
                    .foregroundStyle(AppTheme.gold)
                Text("Ziynet Altın (Yaklaşık)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            HStack(spacing: 8) {
                goldTypePill(title: "Çeyrek", value: quarter)
                goldTypePill(title: "Yarım", value: half)
                goldTypePill(title: "Tam", value: full)
            }
            HStack(spacing: 8) {
                goldTypePill(title: "Külçe", value: bullion)
                goldTypePill(title: "Cumhuriyet", value: republic)
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .transition(.opacity)
    }

    private func goldTypePill(title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.textSecondary)
            Text(viewModel.formatMetalTRY(value))
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(AppTheme.gold)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
                )
        )
    }

    private func metalRow(_ metal: PreciousMetal) -> some View {
        let tryPerGram = viewModel.metalPricesTRYPerGram[metal.code]
        let usdPerOunce = viewModel.metalPricesUSDPerOunce[metal.code]

        return HStack(spacing: 12) {
            // Icon circle
            ZStack {
                Circle()
                    .fill(metalIconGradient(for: metal.code))
                    .frame(width: 42, height: 42)
                Text(metal.icon)
                    .font(.system(size: 20))
            }

            // Name & code
            VStack(alignment: .leading, spacing: 3) {
                Text(metal.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(metal.code)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(AppTheme.textTertiary)
            }

            Spacer()

            // Prices column
            VStack(alignment: .trailing, spacing: 4) {
                // TRY per gram
                if let tryVal = tryPerGram {
                    HStack(spacing: 4) {
                        Text(viewModel.formatMetalTRY(tryVal))
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(metalTextColor(for: metal.code))
                            .contentTransition(.numericText())
                        Text("/gr")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AppTheme.textTertiary)
                    }
                }

                // USD per ounce
                if let usdVal = usdPerOunce {
                    HStack(spacing: 4) {
                        Text(viewModel.formatMetalUSD(usdVal))
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(AppTheme.accent)
                            .contentTransition(.numericText())
                        Text("/oz")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(AppTheme.textTertiary)
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private func metalIconGradient(for code: String) -> LinearGradient {
        switch code {
        case "XAU":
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

    private func metalTextColor(for code: String) -> Color {
        switch code {
        case "XAU": return AppTheme.gold
        case "XAG": return Color(hex: "C0C0C0")
        case "XPT": return Color(hex: "E5E4E2")
        default:    return AppTheme.textPrimary
        }
    }

    // MARK: - Status

    @ViewBuilder
    private var statusSection: some View {
        HStack(spacing: 8) {
            if viewModel.isOfflineMode {
                Label("Çevrimdışı", systemImage: "wifi.slash")
                    .font(.caption).fontWeight(.medium)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Capsule().fill(AppTheme.warning))
                    .transition(.scale.combined(with: .opacity))
            }
            if !viewModel.lastUpdatedText.isEmpty {
                Text(viewModel.lastUpdatedText)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }
        }
        .animation(.easeInOut, value: viewModel.isOfflineMode)
    }

    // MARK: - Error Banner

    private func errorBanner(_ message: String) -> some View {
        VStack(spacing: 12) {
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline)
                .foregroundStyle(AppTheme.negative)
                .multilineTextAlignment(.center)

            Button("Tekrar Dene") {
                Task { await viewModel.loadRates() }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(Capsule().fill(AppTheme.negative))
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                .fill(AppTheme.negative.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                        .strokeBorder(AppTheme.negative.opacity(0.25), lineWidth: 0.5)
                }
        }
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
