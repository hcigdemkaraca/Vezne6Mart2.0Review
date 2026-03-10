//
//  AppTheme.swift
//  DovizDonusturApp
//
//  Premium dark theme design system.
//  Follows 2025/2026 design trends: rich gradients, glass surfaces, vivid accents.
//

import SwiftUI

// MARK: - Design Tokens

/// Centralized design tokens for the app's premium dark-mode experience.
enum AppTheme {

    // MARK: - Background

    /// Deep navy – top of the gradient.
    static let bgPrimary = Color(hex: "0C1222")

    /// Slightly lighter navy – bottom of the gradient.
    static let bgSecondary = Color(hex: "151C30")

    /// Full-screen background gradient (top → bottom).
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [bgPrimary, bgSecondary],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Surfaces

    /// Standard card / section background.
    static let cardBg = Color(hex: "1A2138")

    /// Elevated card for nested or prominent elements.
    static let cardBgElevated = Color(hex: "222B45")

    /// Very subtle overlay for list row hover/highlight.
    static let rowHighlight = Color.white.opacity(0.03)

    // MARK: - Accent

    /// Primary accent – vivid cyan.
    static let accent = Color(hex: "00D2FF")

    /// Secondary accent – electric violet.
    static let accentPurple = Color(hex: "7B61FF")

    /// Warm gold for currency/crypto highlights.
    static let gold = Color(hex: "F0B90B")

    /// Accent gradient (cyan → purple).
    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [accent, accentPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Semantic

    /// Positive change / success.
    static let positive = Color(hex: "34D399")

    /// Negative change / error.
    static let negative = Color(hex: "F87171")

    /// Warning / offline.
    static let warning = Color(hex: "FBBF24")

    // MARK: - Text

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.35)

    // MARK: - Structural

    /// Thin card border.
    static let border = Color.white.opacity(0.08)

    /// Subtle divider inside cards.
    static let divider = Color.white.opacity(0.06)

    // MARK: - Effects

    /// Accent glow for prominent buttons.
    static let accentGlow = accent.opacity(0.3)

    // MARK: - Corner Radii

    static let radiusSm: CGFloat = 12
    static let radiusMd: CGFloat = 16
    static let radiusLg: CGFloat = 20
    static let radiusXl: CGFloat = 24
}

// MARK: - View Modifiers

extension View {

    /// Applies the standard dark card background with a subtle border.
    func themeCard(radius: CGFloat = AppTheme.radiusLg) -> some View {
        self.background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(AppTheme.cardBg)
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(AppTheme.border, lineWidth: 0.5)
                }
        }
    }

    /// Applies a glass-morphism card background.
    func glassCard(radius: CGFloat = AppTheme.radiusMd) -> some View {
        self.background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                }
        }
    }

    /// Premium frosted "liquid glass" card used for gamification modules.
    func liquidGlassCard(radius: CGFloat = AppTheme.radiusLg) -> some View {
        self.background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.6)
                }
                .overlay(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.22),
                                    Color.white.opacity(0.0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .blendMode(.plusLighter)
                }
                .shadow(color: Color.black.opacity(0.28), radius: 20, y: 10)
                .shadow(color: Color.white.opacity(0.05), radius: 4, y: 1)
        }
    }

    /// Full-screen gradient background for main views.
    func themeBackground() -> some View {
        self.background(AppTheme.backgroundGradient.ignoresSafeArea())
    }
}
