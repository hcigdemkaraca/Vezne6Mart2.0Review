//
//  SubscriptionRealityViewModel.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import Foundation
import Observation

// MARK: - Subscription Item

struct SubscriptionItem: Identifiable {
    let id = UUID()
    var name: String
    var monthlyPrice: Double
    var isSelected: Bool
    var icon: String
    let isCustom: Bool
}

// MARK: - ViewModel

@Observable
final class SubscriptionRealityViewModel {

    // MARK: - State

    var subscriptions: [SubscriptionItem] = SubscriptionRealityViewModel.defaultSubscriptions

    var customName: String = ""
    var customPrice: String = ""

    var showCustomInput: Bool = false

    /// Approximate gold price in TRY per gram — updated live if possible.
    var goldPricePerGram: Double = 3_200.0

    /// Quarter gold weight (~1.75 grams).
    private let quarterGoldGrams: Double = 1.75

    // MARK: - Computed

    var selectedSubscriptions: [SubscriptionItem] {
        subscriptions.filter(\.isSelected)
    }

    var totalMonthly: Double {
        selectedSubscriptions.reduce(0) { $0 + $1.monthlyPrice }
    }

    var totalYearly: Double {
        totalMonthly * 12
    }

    var goldGrams: Double {
        guard goldPricePerGram > 0 else { return 0 }
        return totalYearly / goldPricePerGram
    }

    var quarterGoldCount: Int {
        guard goldPricePerGram > 0 else { return 0 }
        let quarterPrice = quarterGoldGrams * goldPricePerGram
        return Int(totalYearly / quarterPrice)
    }

    var goldTwistMessage: String {
        guard totalYearly > 0 else { return "" }
        let grams = String(format: "%.1f", goldGrams)
        let quarters = quarterGoldCount
        if quarters >= 1 {
            return "Yıllık toplam \(formatTRY(totalYearly)) ödüyorsun. Bu parayla her yıl yaklaşık \(quarters) Çeyrek Altın veya \(grams) Gram Altın kenara atabilirdin!"
        } else {
            return "Yıllık toplam \(formatTRY(totalYearly)) ödüyorsun. Bu parayla her yıl yaklaşık \(grams) Gram Altın kenara atabilirdin!"
        }
    }

    // MARK: - Actions

    func toggleSubscription(_ item: SubscriptionItem) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == item.id }) else { return }
        subscriptions[idx].isSelected.toggle()
    }

    func updatePrice(for item: SubscriptionItem, newPrice: Double) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == item.id }) else { return }
        subscriptions[idx].monthlyPrice = newPrice
    }

    func priceText(for item: SubscriptionItem) -> String {
        guard let idx = subscriptions.firstIndex(where: { $0.id == item.id }) else { return "" }
        let price = subscriptions[idx].monthlyPrice
        return price.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", price)
            : String(format: "%.2f", price)
    }

    func setPriceFromText(for item: SubscriptionItem, text: String) {
        let cleaned = text
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        guard let value = Double(cleaned), value >= 0 else { return }
        updatePrice(for: item, newPrice: value)
    }

    func addCustomSubscription() {
        let name = customName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }

        let price = parseNumber(customPrice) ?? 0
        guard price > 0 else { return }

        let item = SubscriptionItem(
            name: name,
            monthlyPrice: price,
            isSelected: true,
            icon: "plus.app",
            isCustom: true
        )
        subscriptions.append(item)
        customName = ""
        customPrice = ""
        showCustomInput = false
    }

    func removeSubscription(_ item: SubscriptionItem) {
        subscriptions.removeAll { $0.id == item.id }
    }

    func fetchGoldPrice() async {
        do {
            let metalPrices = try await MetalService.fetchSpotPricesUSD()
            guard let goldUSDPerOz = metalPrices["XAU"], goldUSDPerOz > 0 else { return }

            let response = try await CurrencyService().fetchRates(base: "USD")
            guard let tryRate = response.rates["TRY"], tryRate > 0 else { return }

            let goldTRYPerGram = (goldUSDPerOz * tryRate) / 31.1035
            goldPricePerGram = goldTRYPerGram
        } catch {
            // Keep fallback value
        }
    }

    // MARK: - Helpers

    func formatTRY(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₺"
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: NSNumber(value: value)) ?? "₺\(Int(value))"
    }

    private func parseNumber(_ text: String) -> Double? {
        let cleaned = text
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        return Double(cleaned)
    }

    // MARK: - Default Data

    static let defaultSubscriptions: [SubscriptionItem] = [
        SubscriptionItem(name: "Netflix", monthlyPrice: 200, isSelected: false, icon: "play.tv", isCustom: false),
        SubscriptionItem(name: "Spotify", monthlyPrice: 60, isSelected: false, icon: "music.note", isCustom: false),
        SubscriptionItem(name: "YouTube Premium", monthlyPrice: 80, isSelected: false, icon: "play.rectangle", isCustom: false),
        SubscriptionItem(name: "iCloud+", monthlyPrice: 50, isSelected: false, icon: "icloud", isCustom: false),
        SubscriptionItem(name: "Apple Music", monthlyPrice: 50, isSelected: false, icon: "music.quarternote.3", isCustom: false),
        SubscriptionItem(name: "Amazon Prime", monthlyPrice: 39, isSelected: false, icon: "shippingbox", isCustom: false),
        SubscriptionItem(name: "Exxen", monthlyPrice: 100, isSelected: false, icon: "tv", isCustom: false),
        SubscriptionItem(name: "BluTV", monthlyPrice: 85, isSelected: false, icon: "play.square", isCustom: false),
        SubscriptionItem(name: "Gain", monthlyPrice: 100, isSelected: false, icon: "film", isCustom: false),
        SubscriptionItem(name: "ChatGPT Plus", monthlyPrice: 650, isSelected: false, icon: "brain.head.profile", isCustom: false),
        SubscriptionItem(name: "Apple TV+", monthlyPrice: 50, isSelected: false, icon: "appletv", isCustom: false),
    ]
}
