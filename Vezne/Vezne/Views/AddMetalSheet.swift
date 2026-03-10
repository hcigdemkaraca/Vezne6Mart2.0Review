//
//  AddMetalSheet.swift
//  DovizDonusturApp
//

import SwiftUI

// MARK: - Add Metal Sheet

/// Bottom-sheet that lets the user pick a precious metal, enter a gram amount,
/// see the live TRY value, and add it to the wallet.
struct AddMetalSheet: View {

    @Bindable var walletViewModel: WalletViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedMetal: PreciousMetal? = MetalData.all.first
    @State private var selectedGoldProduct: GoldProductOption = MetalData.goldProducts[0]
    @State private var gramText: String = ""
    @State private var useManualPurchaseInfo = false
    @State private var manualPurchaseDate: Date = .now
    @State private var manualPurchaseRateText: String = ""
    @FocusState private var isFocused: Bool

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    metalGrid
                    goldProductSection
                    gramInput
                    manualPurchaseSection
                    livePriceCard
                    addButton
                }
                .padding()
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .themeBackground()
            .navigationTitle("Değerli Maden Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { dismiss() }
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
    }

    // MARK: - Metal Selection Grid

    private var metalGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Maden Seçin")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(MetalData.all) { metal in
                    metalCard(metal)
                }
            }
        }
    }

    private func metalCard(_ metal: PreciousMetal) -> some View {
        let isSelected = selectedMetal == metal
        let tryPerGram = walletViewModel.currentRatesToTRY[metal.code]

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                selectedMetal = metal
            }
            HapticManager.lightImpact()
        } label: {
            VStack(spacing: 8) {
                Text(metal.icon)
                    .font(.system(size: 36))

                Text(metal.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : AppTheme.textPrimary)

                Text(metal.code)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(isSelected ? .white.opacity(0.7) : AppTheme.textTertiary)

                if let rate = tryPerGram {
                    Text("₺\(walletViewModel.formatRate(rate))/gr")
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(isSelected ? .white.opacity(0.85) : AppTheme.accent)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                    .fill(isSelected
                          ? AnyShapeStyle(AppTheme.accentGradient)
                          : AnyShapeStyle(AppTheme.cardBgElevated))
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .strokeBorder(
                                isSelected ? Color.clear : AppTheme.border,
                                lineWidth: 0.5
                            )
                    }
            }
            .scaleEffect(isSelected ? 1.03 : 1.0)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Gram Input

    private var gramInput: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(inputTitle)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            HStack {
                Image(systemName: "scalemass")
                    .foregroundStyle(AppTheme.accent)

                TextField(inputPlaceholder, text: $gramText)
                    .keyboardType(.decimalPad)
                    .font(.title3.weight(.semibold).monospacedDigit())
                    .foregroundStyle(AppTheme.textPrimary)
                    .focused($isFocused)

                Text(inputUnitLabel)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textTertiary)
            }
            .padding(16)
            .themeCard(radius: AppTheme.radiusMd)
        }
    }

    // MARK: - Live Price Card

    @ViewBuilder
    private var livePriceCard: some View {
        if let metal = selectedMetal,
           let tryPerGram = effectiveRate,
           let quantity = parseQuantity, quantity > 0 {

            let totalTRY = quantity * tryPerGram

            VStack(spacing: 10) {
                HStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundStyle(AppTheme.gold)
                    Text("Canlı Değer")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                    Spacer()
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(walletViewModel.formatTRY(totalTRY))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                        .contentTransition(.numericText())

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(walletViewModel.formatAmount(quantity)) \(inputUnitLabel) × ₺\(walletViewModel.formatRate(tryPerGram))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(AppTheme.textTertiary)
                    }
                }
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                    .fill(AppTheme.gold.opacity(0.08))
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .strokeBorder(AppTheme.gold.opacity(0.2), lineWidth: 0.5)
                    }
            }
            .animation(.easeOut(duration: 0.25), value: gramText)
        }
    }

    // MARK: - Add Button

    private var addButton: some View {
        Button {
            performAdd()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                Text("Cüzdana Ekle")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background {
                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                    .fill(canAdd ? AppTheme.accentGradient : LinearGradient(
                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
            }
        }
        .disabled(!canAdd)
        .opacity(canAdd ? 1 : 0.6)
    }

    // MARK: - Helpers

    @ViewBuilder
    private var manualPurchaseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Alım tarihini ve kurunu manuel gir", isOn: $useManualPurchaseInfo)
                .tint(AppTheme.accent)
                .font(.subheadline.weight(.semibold))

            if useManualPurchaseInfo {
                VStack(alignment: .leading, spacing: 10) {
                    DatePicker(
                        "Alım Tarihi",
                        selection: $manualPurchaseDate,
                        in: ...Date.now,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.compact)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Alım Kuru (\(rateUnitLabel))")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                        TextField("Örn: 7000,2500", text: manualPurchaseRateBinding)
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
    }

    private var parseGrams: Double? {
        let cleaned = gramText.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    private var parseQuantity: Double? { parseGrams }

    private var inputTitle: String {
        if selectedMetal?.code == "XAU" {
            return selectedGoldProduct.unit == .gram ? "Miktar (gram)" : "Miktar (adet)"
        }
        return "Miktar (gram)"
    }

    private var inputPlaceholder: String {
        if selectedMetal?.code == "XAU", selectedGoldProduct.unit == .piece {
            return "Örn: 1"
        }
        return "Örn: 10"
    }

    private var inputUnitLabel: String {
        if selectedMetal?.code == "XAU" {
            return selectedGoldProduct.unit == .gram ? "gram" : "adet"
        }
        return "gram"
    }

    private var rateUnitLabel: String {
        if selectedMetal?.code == "XAU" {
            return selectedGoldProduct.unit == .gram ? "TRY/gr" : "TRY/adet"
        }
        return "TRY/gr"
    }

    private var effectiveRate: Double? {
        guard let metal = selectedMetal else { return nil }
        if useManualPurchaseInfo {
            let normalized = manualPurchaseRateText.replacingOccurrences(of: ",", with: ".")
            guard let manual = Double(normalized), manual > 0 else { return nil }
            return manual
        }
        if metal.code == "XAU",
           let xauRate = walletViewModel.currentRatesToTRY["XAU"] {
            return xauRate * selectedGoldProduct.gramsPerUnit
        }
        return walletViewModel.currentRatesToTRY[metal.code]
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

    private var canAdd: Bool {
        guard selectedMetal != nil,
              let quantity = parseQuantity, quantity > 0,
              let rate = effectiveRate, rate > 0
        else { return false }
        return true
    }

    private func performAdd() {
        guard let metal = selectedMetal,
              let quantity = parseQuantity, quantity > 0,
              let rate = effectiveRate, rate > 0
        else { return }

        if metal.code == "XAU" {
            walletViewModel.addCustomMetalEntry(
                code: selectedGoldProduct.code,
                name: selectedGoldProduct.title,
                icon: selectedGoldProduct.icon,
                amount: quantity,
                rateToTRY: rate,
                purchaseDate: useManualPurchaseInfo ? manualPurchaseDate : .now
            )
        } else {
            walletViewModel.addMetalEntry(
                metal: metal,
                grams: quantity,
                rateToTRY: rate,
                purchaseDate: useManualPurchaseInfo ? manualPurchaseDate : .now
            )
        }
        dismiss()
    }

    @ViewBuilder
    private var goldProductSection: some View {
        if selectedMetal?.code == "XAU" {
            VStack(alignment: .leading, spacing: 10) {
                Text("Ziynet Altın Seçeneği")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(MetalData.goldProducts) { option in
                        Button {
                            selectedGoldProduct = option
                            HapticManager.selectionChanged()
                        } label: {
                            HStack(spacing: 6) {
                                Text(option.icon)
                                Text(option.shortTitle)
                                    .font(.caption.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .foregroundStyle(selectedGoldProduct == option ? .white : AppTheme.textPrimary)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(
                                        selectedGoldProduct == option
                                        ? AnyShapeStyle(AppTheme.accentGradient)
                                        : AnyShapeStyle(Color.white.opacity(0.06))
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
