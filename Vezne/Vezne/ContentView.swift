//
//  ContentView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI

// MARK: - Content View (Tab Container)

/// Root view of the app that hosts a `TabView` with five tabs.
struct ContentView: View {

    // MARK: - ViewModels

    @Bindable var converterViewModel: ConverterViewModel
    @Bindable var multiConverterViewModel: MultiConverterViewModel
    @Bindable var cryptoConverterViewModel: CryptoConverterViewModel
    @Bindable var walletViewModel: WalletViewModel
    @Bindable var marketDetectiveViewModel: MarketDetectiveViewModel
    @Bindable var subscriptionRealityViewModel: SubscriptionRealityViewModel
    @Bindable var gamificationViewModel: GamificationViewModel

    // MARK: - Local State

    @State private var selectedTab: Tab = .converter

    // MARK: - Tabs

    enum Tab: String {
        case converter
        case rates
        case crypto
        case utilities
        case wallet
    }

    // MARK: - Body

    var body: some View {
        TabView(selection: $selectedTab) {
            ConverterView(viewModel: converterViewModel, walletViewModel: walletViewModel)
                .tabItem {
                    Label("Dönüştür", systemImage: "arrow.left.arrow.right")
                }
                .tag(Tab.converter)

            MultiConverterView(viewModel: multiConverterViewModel)
                .tabItem {
                    Label("Kurlar", systemImage: "list.bullet")
                }
                .tag(Tab.rates)

            NavigationStack {
                VezneIQView(
                    marketDetectiveVM: marketDetectiveViewModel,
                    subscriptionRealityVM: subscriptionRealityViewModel,
                    gamificationVM: gamificationViewModel
                )
            }
            .tabItem {
                Label("Vezne IQ", systemImage: "wrench.and.screwdriver")
            }
            .badge(
                gamificationViewModel.noSpendStreakDays > 0
                    ? String(gamificationViewModel.noSpendStreakDays)
                    : nil
            )
            .tag(Tab.utilities)

            NavigationStack {
                CryptoConverterView(viewModel: cryptoConverterViewModel)
            }
            .tabItem {
                Label("Kripto", systemImage: "bitcoinsign.circle")
            }
            .tag(Tab.crypto)

            WalletView(viewModel: walletViewModel)
                .tabItem {
                    Label("Cüzdan", systemImage: "wallet.pass")
                }
                .tag(Tab.wallet)
        }
        .tint(AppTheme.accent)
    }
}

// MARK: - Preview

#Preview {
    ContentView(
        converterViewModel: ConverterViewModel(),
        multiConverterViewModel: MultiConverterViewModel(),
        cryptoConverterViewModel: CryptoConverterViewModel(),
        walletViewModel: WalletViewModel(),
        marketDetectiveViewModel: MarketDetectiveViewModel(),
        subscriptionRealityViewModel: SubscriptionRealityViewModel(),
        gamificationViewModel: GamificationViewModel()
    )
    .preferredColorScheme(.dark)
}
