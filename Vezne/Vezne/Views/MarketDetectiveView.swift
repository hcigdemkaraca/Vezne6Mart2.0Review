//
//  MarketDetectiveView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import SwiftUI

// MARK: - Market Detective View

struct MarketDetectiveView: View {

    @Bindable var viewModel: MarketDetectiveViewModel
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case priceA, amountA, priceB, amountB
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                productCard(
                    title: "Ürün A",
                    icon: "a.circle.fill",
                    color: AppTheme.accent,
                    price: $viewModel.priceA,
                    amount: $viewModel.amountA,
                    unit: $viewModel.unitA,
                    priceField: .priceA,
                    amountField: .amountA
                )
                productCard(
                    title: "Ürün B",
                    icon: "b.circle.fill",
                    color: AppTheme.accentPurple,
                    price: $viewModel.priceB,
                    amount: $viewModel.amountB,
                    unit: $viewModel.unitB,
                    priceField: .priceB,
                    amountField: .amountB
                )
                actionButtons
                if let error = viewModel.errorMessage {
                    errorBanner(error)
                }
                if let result = viewModel.result {
                    resultCard(result)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .contentShape(Rectangle())
        .onTapGesture { focusedField = nil }
        .themeBackground()
        .navigationTitle("Market Dedektifi")
        .navigationBarTitleDisplayMode(.large)
        .task { await viewModel.fetchLatestDogePrice() }
    }

    // MARK: - Header

    private var headerCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: "cart.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Birim Fiyat Karşılaştırıcı")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Hangi ürün daha karlı? Hemen öğren!")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .liquidGlassCard()
    }

    // MARK: - Product Card

    private func productCard(
        title: String,
        icon: String,
        color: Color,
        price: Binding<String>,
        amount: Binding<String>,
        unit: Binding<UnitType>,
        priceField: Field,
        amountField: Field
    ) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
            }

            HStack(spacing: 12) {
                inputField(label: "Fiyat (₺)", text: price, field: priceField)
                inputField(label: "Miktar", text: amount, field: amountField)
            }

            Picker("Birim", selection: unit) {
                ForEach(UnitType.allCases) { u in
                    Text(u.rawValue).tag(u)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(16)
        .liquidGlassCard()
    }

    // MARK: - Input Field

    private func inputField(
        label: String,
        text: Binding<String>,
        field: Field
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .font(.title3.weight(.semibold).monospacedDigit())
                .foregroundStyle(AppTheme.textPrimary)
                .focused($focusedField, equals: field)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                        .fill(AppTheme.cardBgElevated)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                                .strokeBorder(
                                    focusedField == field ? AppTheme.accent.opacity(0.5) : AppTheme.border,
                                    lineWidth: focusedField == field ? 1 : 0.5
                                )
                        )
                )
        }
    }

    // MARK: - Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                focusedField = nil
                HapticManager.lightImpact()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    viewModel.compare()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.subheadline.weight(.semibold))
                    Text("Kıyasla")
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

            Button {
                HapticManager.lightImpact()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    viewModel.reset()
                }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)
                    .frame(width: 48, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .fill(AppTheme.cardBg)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                                    .strokeBorder(AppTheme.border, lineWidth: 0.5)
                            )
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Result Card

    private func resultCard(_ result: ComparisonResult) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "trophy.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.gold)
                Text("\(result.cheaperProduct) Daha Karlı!")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.positive)
            }

            Divider().background(AppTheme.divider)

            HStack(spacing: 0) {
                unitPriceColumn(
                    label: "Ürün A",
                    value: result.unitPriceA,
                    unit: result.normalizedUnit,
                    isWinner: result.cheaperProduct == "Ürün A"
                )
                Rectangle()
                    .fill(AppTheme.divider)
                    .frame(width: 1)
                    .padding(.vertical, 4)
                unitPriceColumn(
                    label: "Ürün B",
                    value: result.unitPriceB,
                    unit: result.normalizedUnit,
                    isWinner: result.cheaperProduct == "Ürün B"
                )
            }

            HStack(spacing: 6) {
                Image(systemName: "percent")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.accent)
                Text("%\(String(format: "%.1f", result.percentDifference)) daha karlı")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(AppTheme.accent.opacity(0.12))
            )

            if !result.cryptoTwist.isEmpty {
                cryptoTwistBanner(result)
            }
        }
        .padding(20)
        .liquidGlassCard()
        .transition(.asymmetric(
            insertion: .scale(scale: 0.95).combined(with: .opacity),
            removal: .opacity
        ))
    }

    private func unitPriceColumn(label: String, value: Double, unit: String, isWinner: Bool) -> some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)
            Text(String(format: "%.2f", value))
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(isWinner ? AppTheme.positive : AppTheme.textTertiary)
            Text(unit)
                .font(.caption2.weight(.medium))
                .foregroundStyle(AppTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                .fill(isWinner ? AppTheme.positive.opacity(0.08) : Color.clear)
        )
    }

    // MARK: - Crypto Twist

    private func cryptoTwistBanner(_ result: ComparisonResult) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.gold)
                Text("Vezne İpucu")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.gold)
            }

            Text("Buradan \(String(format: "%.2f", result.totalSavings)) TL kâr ettin!")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            Text(result.cryptoTwist)
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                .fill(AppTheme.gold.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                        .strokeBorder(AppTheme.gold.opacity(0.2), lineWidth: 0.5)
                )
        )
    }

    // MARK: - Error

    private func errorBanner(_ message: String) -> some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.subheadline)
            .foregroundStyle(AppTheme.negative)
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                    .fill(AppTheme.negative.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .strokeBorder(AppTheme.negative.opacity(0.25), lineWidth: 0.5)
                    )
            )
            .transition(.opacity)
    }
}
