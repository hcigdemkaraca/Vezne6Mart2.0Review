//
//  VezneApp.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI
import WidgetKit

@main
struct VezneApp: App {

    // MARK: - ViewModels

    /// 1-to-1 fiat converter.
    @State private var converterViewModel = ConverterViewModel()

    /// Multi-fiat rate list.
    @State private var multiConverterViewModel = MultiConverterViewModel()

    /// Crypto converter (list-based cross-rate view).
    @State private var cryptoConverterViewModel = CryptoConverterViewModel()

    /// Currency wallet / portfolio tracker.
    @State private var walletViewModel = WalletViewModel()

    /// Market detective (unit price comparator).
    @State private var marketDetectiveViewModel = MarketDetectiveViewModel()

    /// Subscription reality checker.
    @State private var subscriptionRealityViewModel = SubscriptionRealityViewModel()

    /// Streak + waiting-room gamification module.
    @State private var gamificationViewModel = GamificationViewModel()

    // MARK: - Splash State

    @State private var showSplash = true

    /// Tracks the app's lifecycle phase for widget refresh.
    @Environment(\.scenePhase) private var scenePhase

    // MARK: - Scene

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView(
                    converterViewModel: converterViewModel,
                    multiConverterViewModel: multiConverterViewModel,
                    cryptoConverterViewModel: cryptoConverterViewModel,
                    walletViewModel: walletViewModel,
                    marketDetectiveViewModel: marketDetectiveViewModel,
                    subscriptionRealityViewModel: subscriptionRealityViewModel,
                    gamificationViewModel: gamificationViewModel
                )
                .opacity(showSplash ? 0 : 1)

                if showSplash {
                    SplashScreenView {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showSplash = false
                        }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .preferredColorScheme(.dark)
            .tint(AppTheme.accent)
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    // Uygulama ön plana geldiğinde widget'ı güncelle
                    WidgetCenter.shared.reloadTimelines(ofKind: "DovizWidget")
                }
            }
        }
    }
}
