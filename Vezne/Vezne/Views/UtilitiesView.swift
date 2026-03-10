//
//  UtilitiesView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import SwiftUI

// MARK: - Utilities View (Araçlar Tab)

struct UtilitiesView: View {

    @Bindable var marketDetectiveVM: MarketDetectiveViewModel
    @Bindable var subscriptionRealityVM: SubscriptionRealityViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroSection

                    NavigationLink {
                        MarketDetectiveView(viewModel: marketDetectiveVM)
                    } label: {
                        toolCard(
                            icon: "cart.fill",
                            iconColor: AppTheme.accent,
                            title: "Market Dedektifi",
                            subtitle: "Birim fiyat karşılaştırıcı — hangi ürün daha karlı?",
                            badge: "Yeni"
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        SubscriptionRealityView(viewModel: subscriptionRealityVM)
                    } label: {
                        toolCard(
                            icon: "creditcard.fill",
                            iconColor: AppTheme.accentPurple,
                            title: "Abonelik Gerçeği",
                            subtitle: "Aylık küçük ödemeler yılda ne tutuyor? Altınla karşılaştır!",
                            badge: "Yeni"
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .themeBackground()
            .navigationTitle("Araçlar")
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.title3)
                    .foregroundStyle(AppTheme.gold)
                Text("Değer Analizi")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }
            Text("Harcamalarını analiz et, tasarrufunu yatırıma dönüştür.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .lineSpacing(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: AppTheme.radiusXl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.gold.opacity(0.15),
                            AppTheme.accentPurple.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.radiusXl, style: .continuous)
                        .strokeBorder(AppTheme.gold.opacity(0.2), lineWidth: 0.5)
                }
        }
    }

    // MARK: - Tool Card

    private func toolCard(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        badge: String? = nil
    ) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 52, height: 52)
                Image(systemName: icon)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(iconColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)

                    if let badge {
                        Text(badge)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(
                                Capsule().fill(AppTheme.accentGradient)
                            )
                    }
                }

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.textTertiary)
        }
        .padding(16)
        .themeCard()
    }
}
