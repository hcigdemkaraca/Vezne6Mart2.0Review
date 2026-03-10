//
//  GamificationViewModel.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 19.02.2026.
//

import Foundation
import Observation

@Observable
final class GamificationViewModel {

    // MARK: - Streak

    var noSpendStreakDays: Int = 0
    var lastNoSpendUpdateDate: Date?

    // MARK: - Waiting Room

    var waitingRoomItems: [WaitingRoomItem] = []
    var waitingRoomSavedItems: [WaitingRoomSavedItem] = []
    var waitingRoomNameInput: String = ""
    var waitingRoomPriceInput: String = ""

    // MARK: - Reward State

    var showSuccessAnimation: Bool = false
    var successTitle: String = "Başarılı!"
    var successMessage: String = ""
    var totalSavedFromWaitingRoom: Double = 0

    // MARK: - Persistence

    private let defaults = UserDefaults.standard
    private let streakKey = "gamification_no_spend_streak_days"
    private let lastDateKey = "gamification_no_spend_last_date"
    private let waitingRoomKey = "gamification_waiting_room_items"
    private let waitingRoomSavedKey = "gamification_waiting_room_saved_items"
    private let totalSavedKey = "gamification_waiting_room_saved_total"

    init() {
        load()
    }

    // MARK: - Derived UI

    var streakTitle: String {
        noSpendStreakDays >= 30 ? "Alev Modu" : "Sıfır Harcama Serisi"
    }

    var streakSubtitle: String {
        if noSpendStreakDays == 0 {
            return "Bugün başlayarak ilk serini oluştur."
        }
        return "\(noSpendStreakDays) gündür dürtüsel harcama yok. Harika ilerliyorsun!"
    }

    var crystalIcon: String {
        noSpendStreakDays >= 7 ? "sparkles" : "flame.fill"
    }

    var streakProgress: Double {
        min(Double(noSpendStreakDays) / 30.0, 1.0)
    }

    var canAddWaitingItem: Bool {
        !waitingRoomNameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && parsePrice(waitingRoomPriceInput) > 0
    }

    // MARK: - Actions

    @discardableResult
    func markTodayAsNoSpend() -> Bool {
        let today = Calendar.current.startOfDay(for: .now)
        let previous = lastNoSpendUpdateDate.map { Calendar.current.startOfDay(for: $0) }
        var didIncrease = false

        if let previous {
            let dayDiff = Calendar.current.dateComponents([.day], from: previous, to: today).day ?? 0
            if dayDiff == 0 {
                return false
            } else if dayDiff == 1 {
                noSpendStreakDays += 1
                didIncrease = true
            } else {
                noSpendStreakDays = 1
                didIncrease = true
            }
        } else {
            noSpendStreakDays = max(noSpendStreakDays, 1)
            didIncrease = true
        }

        lastNoSpendUpdateDate = today
        persist()
        return didIncrease
    }

    func resetStreak() {
        noSpendStreakDays = 0
        lastNoSpendUpdateDate = nil
        persist()
    }

    func addWaitingRoomItem() {
        let trimmedName = waitingRoomNameInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let price = parsePrice(waitingRoomPriceInput)
        guard !trimmedName.isEmpty, price > 0 else { return }

        waitingRoomItems.insert(
            WaitingRoomItem(name: trimmedName, priceTRY: price),
            at: 0
        )

        waitingRoomNameInput = ""
        waitingRoomPriceInput = ""
        persist()
    }

    /// Marks a waiting-room purchase as cancelled and rewards the user.
    func cancelPurchase(_ item: WaitingRoomItem) {
        waitingRoomItems.removeAll { $0.id == item.id }
        totalSavedFromWaitingRoom += item.priceTRY
        waitingRoomSavedItems.insert(
            WaitingRoomSavedItem(
                name: item.name,
                savedAmountTRY: item.priceTRY,
                createdAt: item.createdAt,
                cancelledAt: .now
            ),
            at: 0
        )
        successTitle = "Bekleme Odası Başarısı"
        successMessage = "Harika! \(formatTRY(item.priceTRY)) cebinde kaldı."
        showSuccessAnimation = true

        // Cancelling impulse purchase counts toward no-spend habit.
        markTodayAsNoSpend()
        persist()
    }

    func dismissSuccessAnimation() {
        showSuccessAnimation = false
    }

    /// Triggers reward feedback when user manually marks today as no-spend.
    func celebrateNoSpendMarkIfNeeded() {
        let didIncrease = markTodayAsNoSpend()
        guard didIncrease else { return }

        successTitle = "Sıfır Harcama Serisi"
        successMessage = "Seri korundu! Bugün de dürtüsel harcama yapmadın. 🔥"
        showSuccessAnimation = true
    }

    // MARK: - Formatting

    func formatTRY(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₺"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "₺\(Int(value))"
    }

    func waitingDurationText(for item: WaitingRoomSavedItem) -> String {
        let components = Calendar.current.dateComponents([.day, .hour], from: item.createdAt, to: item.cancelledAt)
        let days = max(components.day ?? 0, 0)
        let hours = max(components.hour ?? 0, 0)

        if days > 0 {
            return "\(days) gün bekledin"
        }
        return "\(max(hours, 1)) saat bekledin"
    }

    // MARK: - Private

    private func parsePrice(_ text: String) -> Double {
        let cleaned = text
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return Double(cleaned) ?? 0
    }

    private func load() {
        noSpendStreakDays = defaults.integer(forKey: streakKey)

        if let date = defaults.object(forKey: lastDateKey) as? Date {
            lastNoSpendUpdateDate = date
        }

        totalSavedFromWaitingRoom = defaults.double(forKey: totalSavedKey)

        if let data = defaults.data(forKey: waitingRoomKey),
           let decoded = try? JSONDecoder().decode([WaitingRoomItem].self, from: data) {
            waitingRoomItems = decoded
        }

        if let data = defaults.data(forKey: waitingRoomSavedKey),
           let decoded = try? JSONDecoder().decode([WaitingRoomSavedItem].self, from: data) {
            waitingRoomSavedItems = decoded
        }
    }

    private func persist() {
        defaults.set(noSpendStreakDays, forKey: streakKey)
        defaults.set(lastNoSpendUpdateDate, forKey: lastDateKey)
        defaults.set(totalSavedFromWaitingRoom, forKey: totalSavedKey)

        if let data = try? JSONEncoder().encode(waitingRoomItems) {
            defaults.set(data, forKey: waitingRoomKey)
        }

        if let data = try? JSONEncoder().encode(waitingRoomSavedItems) {
            defaults.set(data, forKey: waitingRoomSavedKey)
        }
    }
}
