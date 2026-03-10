//
//  SplashScreenView.swift
//  Vezne
//
//  Animated splash screen shown at app launch.
//

import SwiftUI

struct SplashScreenView: View {

    // MARK: - Animation State

    @State private var logoScale: CGFloat = 0.4
    @State private var logoOpacity: Double = 0
    @State private var ringScale: CGFloat = 0.6
    @State private var ringOpacity: Double = 0
    @State private var ring2Scale: CGFloat = 0.5
    @State private var ring2Opacity: Double = 0
    @State private var shimmerOffset: CGFloat = -200
    @State private var glowOpacity: Double = 0
    @State private var particlesVisible: Bool = false

    /// Called when the splash animation finishes.
    var onFinished: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            background
            particles
            pulsingRings
            logoView
            shimmerOverlay
        }
        .ignoresSafeArea()
        .onAppear(perform: startAnimations)
    }

    // MARK: - Background

    private var background: some View {
        ZStack {
            Color(red: 0.047, green: 0.071, blue: 0.133)

            RadialGradient(
                colors: [
                    AppTheme.accent.opacity(0.08),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 350
            )
            .opacity(glowOpacity)

            RadialGradient(
                colors: [
                    AppTheme.accentPurple.opacity(0.06),
                    Color.clear
                ],
                center: .center,
                startRadius: 50,
                endRadius: 400
            )
            .opacity(glowOpacity)
        }
    }

    // MARK: - Pulsing Rings

    private var pulsingRings: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            AppTheme.accent.opacity(0.3),
                            AppTheme.accentPurple.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
                .frame(width: 260, height: 260)
                .scaleEffect(ringScale)
                .opacity(ringOpacity)

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            AppTheme.accentPurple.opacity(0.2),
                            AppTheme.accent.opacity(0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
                .frame(width: 320, height: 320)
                .scaleEffect(ring2Scale)
                .opacity(ring2Opacity)
        }
    }

    // MARK: - Logo

    private var logoView: some View {
        Image("SplashLogo")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 200, height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
            .shadow(color: AppTheme.accent.opacity(0.4), radius: 30, x: 0, y: 0)
            .shadow(color: AppTheme.accentPurple.opacity(0.2), radius: 50, x: 0, y: 10)
            .scaleEffect(logoScale)
            .opacity(logoOpacity)
    }

    // MARK: - Shimmer

    private var shimmerOverlay: some View {
        Image("SplashLogo")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 200, height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 44, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0),
                                Color.white.opacity(0.15),
                                Color.white.opacity(0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(x: shimmerOffset)
                    .clipped()
            }
            .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
            .scaleEffect(logoScale)
            .opacity(logoOpacity)
            .allowsHitTesting(false)
    }

    // MARK: - Floating Particles

    private var particles: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                Circle()
                    .fill(i.isMultiple(of: 2) ? AppTheme.accent : AppTheme.accentPurple)
                    .frame(width: CGFloat.random(in: 3...6), height: CGFloat.random(in: 3...6))
                    .offset(
                        x: CGFloat.random(in: -150...150),
                        y: CGFloat.random(in: -250...250)
                    )
                    .opacity(particlesVisible ? Double.random(in: 0.2...0.5) : 0)
                    .blur(radius: 1)
            }
        }
    }

    // MARK: - Animation Sequence

    private func startAnimations() {
        // Phase 1: Glow background
        withAnimation(.easeOut(duration: 0.6)) {
            glowOpacity = 1
        }

        // Phase 2: Logo enters
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.15)) {
            logoScale = 1.0
            logoOpacity = 1
        }

        // Phase 3: Rings pulse out
        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            ringScale = 1.0
            ringOpacity = 1
        }
        withAnimation(.easeOut(duration: 1.2).delay(0.5)) {
            ring2Scale = 1.0
            ring2Opacity = 0.6
        }

        // Phase 4: Particles appear
        withAnimation(.easeIn(duration: 0.8).delay(0.5)) {
            particlesVisible = true
        }

        // Phase 5: Shimmer sweep
        withAnimation(.easeInOut(duration: 0.7).delay(0.9)) {
            shimmerOffset = 200
        }

        // Phase 6: Rings fade out
        withAnimation(.easeIn(duration: 0.6).delay(1.6)) {
            ringOpacity = 0
            ring2Opacity = 0
        }

        // Phase 7: Finish
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            onFinished()
        }
    }
}

// MARK: - Preview

#Preview {
    SplashScreenView {
        print("Splash finished")
    }
    .preferredColorScheme(.dark)
}
