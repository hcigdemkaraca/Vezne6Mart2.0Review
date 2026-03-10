//
//  BadgeSuccessView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 03.03.2026.
//

import SwiftUI
import SpriteKit
import UIKit

struct BadgeSuccessView: View {

    let onClose: () -> Void
    @State private var sheenOffset: CGFloat = -1.2

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .overlay(
                    RadialGradient(
                        colors: [
                            AppTheme.accent.opacity(0.22),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 40,
                        endRadius: 360
                    )
                )
                .ignoresSafeArea()

            VStack(spacing: 14) {
                SpriteView(scene: badgeScene, options: [.allowsTransparency])
                    .frame(height: 228)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.24), lineWidth: 0.65)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .inset(by: 1.2)
                                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.6)
                            )
                            .shadow(color: AppTheme.accent.opacity(0.16), radius: 16, y: 7)
                    )

                Text("Sıfır Harcama Serisi")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Seri korundu! Bugün de dürtüsel harcama yapmadın. 🔥")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    }
                    onClose()
                } label: {
                    Text("Harika!")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(AppTheme.accentGradient)
                                .shadow(color: AppTheme.accentGlow, radius: 14, y: 6)
                        )
                }
                .buttonStyle(PremiumPressStyle())
            }
            .padding(22)
            .frame(maxWidth: 350)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.24), lineWidth: 0.7)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .inset(by: 1.5)
                            .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.26),
                                        Color.white.opacity(0.0)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .blendMode(.plusLighter)
                    )
                    .overlay {
                        GeometryReader { proxy in
                            let width = proxy.size.width
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.clear,
                                            Color.white.opacity(0.22),
                                            Color.clear
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: width * 0.42)
                                .offset(x: sheenOffset * width)
                                .blur(radius: 8)
                                .blendMode(.screen)
                                .allowsHitTesting(false)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    }
                    .shadow(color: Color.black.opacity(0.28), radius: 22, y: 12)
                    .shadow(color: AppTheme.accent.opacity(0.10), radius: 12, y: 3)
            )
            .onAppear {
                withAnimation(.linear(duration: 2.3).repeatForever(autoreverses: false)) {
                    sheenOffset = 1.3
                }
            }
        }
    }

    private var badgeScene: SKScene {
        let scene = BadgeSuccessScene(size: CGSize(width: 360, height: 280))
        scene.scaleMode = .resizeFill
        scene.backgroundColor = .clear
        return scene
    }
}

private struct PremiumPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

