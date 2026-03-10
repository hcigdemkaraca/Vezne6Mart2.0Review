//
//  StreakSuccessView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 03.03.2026.
//

import SwiftUI
import SpriteKit
import UIKit

/// Premium liquid-glass success modal.
struct StreakSuccessView: View {

    let onClose: () -> Void

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .opacity(0.82)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                SpriteView(
                    scene: {
                        let scene = StreakSuccessScene(size: CGSize(width: 360, height: 280))
                        scene.backgroundColor = .clear
                        return scene
                    }(),
                    options: [.allowsTransparency]
                )
                .frame(height: 210)
                .allowsHitTesting(false)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.03))
                )

                Text("Zero Spend Streak")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Streak preserved! You didn't make an impulsive spend today. 🔥")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 6)

                Button {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    onClose()
                } label: {
                    Text("Awesome!")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [AppTheme.accent, AppTheme.accentPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .frame(maxWidth: 340)
            .liquidGlassCard(radius: 24)
            .shadow(color: AppTheme.accent.opacity(0.25), radius: 20, y: 8)
        }
    }
}
