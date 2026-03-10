//
//  VezneIQView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 03.03.2026.
//

import SwiftUI

/// Main intelligence hub for behavior + decision tools.
struct VezneIQView: View {

    @Bindable var marketDetectiveVM: MarketDetectiveViewModel
    @Bindable var subscriptionRealityVM: SubscriptionRealityViewModel
    @Bindable var gamificationVM: GamificationViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                toolsSection
                GamificationView(viewModel: gamificationVM)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .themeBackground()
        .navigationTitle("Vezne IQ")
    }

    // MARK: - Tools

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            toolsHeroCard

            NavigationLink {
                MarketDetectiveView(viewModel: marketDetectiveVM)
            } label: {
                toolCard(
                    icon: "cart.fill",
                    iconColor: AppTheme.accent,
                    title: "Market Dedektifi",
                    subtitle: "Birim fiyat karşılaştırıcı — hangi ürün daha karlı?",
                    badge: "Önerilen",
                    quickAction: "Başla"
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
                    subtitle: "Aylık küçük ödemeler yılda ne tutuyor? Altınla karşılaştır.",
                    quickAction: "Başla"
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var toolsHeroCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "brain.head.profile")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Karar Araçları")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Bugün için en doğru finansal kararı ver. 2 araç hazır.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer()
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: AppTheme.radiusLg, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.accent.opacity(0.18),
                            AppTheme.accentPurple.opacity(0.12)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.radiusLg, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.6)
                }
                .shadow(color: AppTheme.accent.opacity(0.2), radius: 12, y: 5)
        }
    }

    private func toolCard(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        badge: String? = nil,
        quickAction: String? = nil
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
                HStack(spacing: 6) {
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

            if let quickAction {
                Text(quickAction)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(iconColor))
            } else {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textTertiary)
            }
        }
        .padding(16)
        .liquidGlassCard()
    }
}
