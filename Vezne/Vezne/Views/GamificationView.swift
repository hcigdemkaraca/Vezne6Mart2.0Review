//
//  GamificationView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 19.02.2026.
//

import SwiftUI

/// Premium gamification module:
/// - No-spend streak card
/// - Waiting room list
/// - Success reward animation
struct GamificationView: View {

    @Bindable var viewModel: GamificationViewModel
    @FocusState private var focusedField: WaitingField?
    @State private var animateStreakIcon = false
    @State private var showCelebrationSheet = false

    private enum WaitingField: Hashable {
        case name
        case price
    }

    var body: some View {
        VStack(spacing: 16) {
            noSpendStreakCard
            waitingRoomCard
        }
        .onChange(of: viewModel.showSuccessAnimation) { _, isShown in
            showCelebrationSheet = isShown
        }
        .fullScreenCover(isPresented: $showCelebrationSheet) {
            BadgeSuccessView {
                viewModel.dismissSuccessAnimation()
                showCelebrationSheet = false
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.noSpendStreakDays)
    }

    // MARK: - No-Spend Streak

    private var noSpendStreakCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.gold.opacity(0.35), AppTheme.accent.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: viewModel.crystalIcon)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppTheme.gold)
                        .shadow(color: AppTheme.gold.opacity(0.45), radius: 8)
                        .scaleEffect(animateStreakIcon ? 1.18 : 1.0)
                        .animation(.spring(response: 0.35, dampingFraction: 0.55), value: animateStreakIcon)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.streakTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(viewModel.streakSubtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(viewModel.noSpendStreakDays)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("gün")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            ProgressView(value: viewModel.streakProgress)
                .tint(AppTheme.gold)
                .progressViewStyle(.linear)

            HStack(spacing: 10) {
                Button {
                    HapticManager.success()
                    viewModel.celebrateNoSpendMarkIfNeeded()
                    animateStreakIcon.toggle()
                } label: {
                    Label("Bugünü İşaretle", systemImage: "checkmark.seal.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(AppTheme.accentGradient))
                }
                .buttonStyle(.plain)

                Button {
                    HapticManager.lightImpact()
                    viewModel.resetStreak()
                } label: {
                    Text("Sıfırla")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .liquidGlassCard()
    }

    // MARK: - Waiting Room

    private var waitingRoomCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Bekleme Odası", systemImage: "hourglass.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Text("Toplam Tasarruf \(viewModel.formatTRY(viewModel.totalSavedFromWaitingRoom))")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppTheme.positive)
            }

            HStack(spacing: 10) {
                TextField("Ürün adı (örn. Kulaklık)", text: $viewModel.waitingRoomNameInput)
                    .focused($focusedField, equals: .name)
                    .textInputAutocapitalization(.words)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
                            )
                    )

                TextField("₺", text: $viewModel.waitingRoomPriceInput)
                    .focused($focusedField, equals: .price)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(width: 88)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
                            )
                    )

                Button {
                    focusedField = nil
                    HapticManager.lightImpact()
                    viewModel.addWaitingRoomItem()
                } label: {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(AppTheme.accent))
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.canAddWaitingItem)
                .opacity(viewModel.canAddWaitingItem ? 1 : 0.45)
            }

            if viewModel.waitingRoomItems.isEmpty {
                Text("Henüz ürün eklenmedi. Dürtüsel satın almaları buraya at ve 24 saat bekle.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.waitingRoomItems) { item in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppTheme.textPrimary)
                                Text(item.createdAt, style: .relative)
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.textTertiary)
                            }
                            Spacer()
                            Text(viewModel.formatTRY(item.priceTRY))
                                .font(.subheadline.weight(.bold).monospacedDigit())
                                .foregroundStyle(AppTheme.gold)

                            Button {
                                HapticManager.success()
                                viewModel.cancelPurchase(item)
                            } label: {
                                Text("Vazgeçtim")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(AppTheme.positive))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color.white.opacity(0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                                )
                        )
                    }
                }
            }

            if !viewModel.waitingRoomSavedItems.isEmpty {
                Divider()
                    .background(AppTheme.divider)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Tasarruf Geçmişi", systemImage: "list.bullet.rectangle.portrait.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer()
                        Text("\(viewModel.waitingRoomSavedItems.count) kayıt")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(AppTheme.textTertiary)
                    }

                    ForEach(viewModel.waitingRoomSavedItems) { item in
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(AppTheme.textPrimary)
                                Text("Eklendi: \(item.createdAt, format: .dateTime.day().month().year())")
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.textTertiary)
                                Text("Vazgeçildi: \(item.cancelledAt, format: .dateTime.day().month().year()) · \(viewModel.waitingDurationText(for: item))")
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                            Spacer()
                            Text("+\(viewModel.formatTRY(item.savedAmountTRY))")
                                .font(.caption.weight(.bold).monospacedDigit())
                                .foregroundStyle(AppTheme.positive)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
                                )
                        )
                    }
                }
            }
        }
        .padding(18)
        .liquidGlassCard()
    }

}
