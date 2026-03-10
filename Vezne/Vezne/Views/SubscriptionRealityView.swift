//
//  SubscriptionRealityView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import SwiftUI

// MARK: - Subscription Reality View

struct SubscriptionRealityView: View {

    @Bindable var viewModel: SubscriptionRealityViewModel
    @FocusState private var focusedField: UUID?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                subscriptionList
                addCustomButton
                if viewModel.showCustomInput {
                    customInputSection
                }
                if viewModel.totalMonthly > 0 {
                    resultSection
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .themeBackground()
        .navigationTitle("Abonelik Gerçeği")
        .navigationBarTitleDisplayMode(.large)
        .task { await viewModel.fetchGoldPrice() }
    }

    // MARK: - Header

    private var headerCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.accentPurple.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: "creditcard.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppTheme.accentPurple)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Abonelik Hesaplayıcı")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Aylık küçük ödemeler yılda ne tutuyor?")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .themeCard()
    }

    // MARK: - Subscription List

    private var subscriptionList: some View {
        VStack(spacing: 0) {
            ForEach(Array(viewModel.subscriptions.enumerated()), id: \.element.id) { index, item in
                subscriptionRow(item)

                if index < viewModel.subscriptions.count - 1 {
                    Divider()
                        .background(AppTheme.divider)
                        .padding(.leading, 56)
                }
            }
        }
        .padding(.vertical, 4)
        .themeCard(radius: AppTheme.radiusMd)
    }

    private func subscriptionRow(_ item: SubscriptionItem) -> some View {
        let isEditingPrice = focusedField == item.id

        return HStack(spacing: 12) {
            Button {
                HapticManager.lightImpact()
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.toggleSubscription(item)
                }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(item.isSelected ? AppTheme.accent : AppTheme.cardBgElevated)
                        .frame(width: 26, height: 26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(
                                    item.isSelected ? AppTheme.accent : AppTheme.border,
                                    lineWidth: item.isSelected ? 0 : 1
                                )
                        )

                    if item.isSelected {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            Image(systemName: item.icon)
                .font(.body.weight(.medium))
                .foregroundStyle(item.isSelected ? AppTheme.accent : AppTheme.textTertiary)
                .frame(width: 24)

            Text(item.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(item.isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                .lineLimit(1)

            Spacer()

            HStack(spacing: 2) {
                Text("₺")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textTertiary)

                TextField(
                    "0",
                    text: Binding(
                        get: { viewModel.priceText(for: item) },
                        set: { viewModel.setPriceFromText(for: item, text: $0) }
                    )
                )
                .keyboardType(.decimalPad)
                .font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundStyle(item.isSelected ? AppTheme.accent : AppTheme.textTertiary)
                .multilineTextAlignment(.trailing)
                .focused($focusedField, equals: item.id)
                .frame(width: 56)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(isEditingPrice ? AppTheme.cardBgElevated : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(
                                    isEditingPrice ? AppTheme.accent.opacity(0.4) : Color.clear,
                                    lineWidth: 0.5
                                )
                        )
                )
            }

            if item.isCustom {
                Button {
                    withAnimation(.easeInOut) {
                        viewModel.removeSubscription(item)
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.body)
                        .foregroundStyle(AppTheme.textTertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }

    // MARK: - Add Custom

    private var addCustomButton: some View {
        Button {
            HapticManager.lightImpact()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                viewModel.showCustomInput.toggle()
            }
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(AppTheme.accentPurple.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: viewModel.showCustomInput ? "minus" : "plus")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.accentPurple)
                }
                Text("Özel Abonelik Ekle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                    .fill(AppTheme.cardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .strokeBorder(AppTheme.accentPurple.opacity(0.2), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var customInputSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Abonelik Adı")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                    TextField("Örn: Disney+", text: $viewModel.customName)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                                .fill(AppTheme.cardBgElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                                        .strokeBorder(AppTheme.border, lineWidth: 0.5)
                                )
                        )
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Aylık (₺)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                    TextField("0", text: $viewModel.customPrice)
                        .keyboardType(.decimalPad)
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                                .fill(AppTheme.cardBgElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                                        .strokeBorder(AppTheme.border, lineWidth: 0.5)
                                )
                        )
                        .frame(width: 100)
                }
            }

            Button {
                focusedField = nil
                HapticManager.lightImpact()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    viewModel.addCustomSubscription()
                }
            } label: {
                Text("Ekle")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.radiusMd, style: .continuous)
                            .fill(AppTheme.accentPurple)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .themeCard()
        .transition(.asymmetric(
            insertion: .scale(scale: 0.95).combined(with: .opacity),
            removal: .opacity
        ))
    }

    // MARK: - Result Section

    private var resultSection: some View {
        VStack(spacing: 18) {
            // Monthly / Yearly summary
            HStack(spacing: 0) {
                costColumn(
                    label: "Aylık Toplam",
                    value: viewModel.formatTRY(viewModel.totalMonthly),
                    isHighlight: false
                )
                Rectangle()
                    .fill(AppTheme.divider)
                    .frame(width: 1)
                    .padding(.vertical, 8)
                costColumn(
                    label: "Yıllık Toplam",
                    value: viewModel.formatTRY(viewModel.totalYearly),
                    isHighlight: true
                )
            }

            Divider().background(AppTheme.divider)

            // Selected list summary
            VStack(alignment: .leading, spacing: 8) {
                Text("Seçili Abonelikler (\(viewModel.selectedSubscriptions.count))")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)

                ForEach(viewModel.selectedSubscriptions) { item in
                    HStack {
                        Image(systemName: item.icon)
                            .font(.caption)
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 18)
                        Text(item.name)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                        Text("₺\(String(format: "%.0f", item.monthlyPrice))/ay")
                            .font(.caption.weight(.medium).monospacedDigit())
                            .foregroundStyle(AppTheme.textTertiary)
                    }
                }
            }

            // Gold twist
            if !viewModel.goldTwistMessage.isEmpty {
                goldTwistBanner
            }
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: AppTheme.radiusLg, style: .continuous)
                .fill(AppTheme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.radiusLg, style: .continuous)
                        .strokeBorder(AppTheme.negative.opacity(0.3), lineWidth: 1)
                )
        }
        .transition(.asymmetric(
            insertion: .scale(scale: 0.95).combined(with: .opacity),
            removal: .opacity
        ))
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.totalMonthly)
    }

    private func costColumn(label: String, value: String, isHighlight: Bool) -> some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(isHighlight ? .title.weight(.bold).monospacedDigit() : .title3.weight(.semibold).monospacedDigit())
                .foregroundStyle(isHighlight ? AppTheme.negative : AppTheme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    // MARK: - Gold Twist

    private var goldTwistBanner: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.gold)
                Text("Vezne İpucu")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.gold)
            }

            Text(viewModel.goldTwistMessage)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            HStack(spacing: 16) {
                statBadge(
                    icon: "circle.fill",
                    value: "\(String(format: "%.1f", viewModel.goldGrams))g",
                    label: "Altın"
                )
                if viewModel.quarterGoldCount >= 1 {
                    statBadge(
                        icon: "circle.fill",
                        value: "\(viewModel.quarterGoldCount)",
                        label: "Çeyrek Altın"
                    )
                }
            }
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

    private func statBadge(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 8))
                .foregroundStyle(AppTheme.gold)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline.weight(.bold).monospacedDigit())
                    .foregroundStyle(AppTheme.gold)
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textTertiary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                .fill(AppTheme.gold.opacity(0.1))
        )
    }
}
