//
//  DovizWidget.swift
//  DovizWidget
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Theme (mirrors AppTheme colours)

private enum WidgetTheme {
    static let bgPrimary = Color(red: 0.047, green: 0.071, blue: 0.133)       // #0C1222
    static let bgSecondary = Color(red: 0.082, green: 0.110, blue: 0.188)     // #151C30
    static let cardBg = Color(red: 0.102, green: 0.129, blue: 0.220)          // #1A2138
    static let accent = Color(red: 0.0, green: 0.824, blue: 1.0)              // #00D2FF
    static let accentPurple = Color(red: 0.482, green: 0.380, blue: 1.0)      // #7B61FF
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.35)
    static let divider = Color.white.opacity(0.08)
    static let positive = Color(red: 0.204, green: 0.827, blue: 0.600)        // #34D399
}

// MARK: - Timeline Entry

/// Data model for a single widget snapshot.
struct CurrencyRateEntry: TimelineEntry {
    let date: Date
    let items: [CurrencyRateItem]
    let isPlaceholder: Bool

    struct CurrencyRateItem: Identifiable {
        let id = UUID()
        let code: String
        let flag: String
        let name: String
        let rate: Double
        let symbol: String
    }
}

// MARK: - Timeline Provider

struct CurrencyRateProvider: TimelineProvider {

    /// Placeholder shown while the widget loads.
    func placeholder(in context: Context) -> CurrencyRateEntry {
        CurrencyRateEntry(
            date: .now,
            items: Self.sampleItems,
            isPlaceholder: true
        )
    }

    /// Snapshot shown in the widget gallery – fetches real data when possible.
    func getSnapshot(in context: Context, completion: @escaping (CurrencyRateEntry) -> Void) {
        if context.isPreview {
            // Widget galerisi ön izlemesinde örnek veri göster
            completion(placeholder(in: context))
        } else {
            // Gerçek veriyi çek
            Task {
                let entry = await fetchEntry()
                completion(entry)
            }
        }
    }

    /// Produces a timeline of entries. Refreshes every 5 minutes.
    func getTimeline(in context: Context, completion: @escaping (Timeline<CurrencyRateEntry>) -> Void) {
        Task {
            let entry = await fetchEntry()
            let refreshInterval: TimeInterval = 5 * 60
            let nextUpdate = Date.now.addingTimeInterval(refreshInterval)
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }

    // MARK: - Networking

    /// Fetches latest rates from the Frankfurter API with retry support.
    private func fetchEntry() async -> CurrencyRateEntry {
        let maxRetries = 2
        for attempt in 0...maxRetries {
            if attempt > 0 {
                // Retry öncesi kısa bekleme (2s, 4s)
                try? await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
            }

            guard let url = URL(string: "https://api.frankfurter.app/latest?from=TRY") else {
                return CurrencyRateEntry(date: .now, items: Self.sampleItems, isPlaceholder: false)
            }

            do {
                let (data, response) = try await URLSession.shared.data(from: url)

                // HTTP durum kodu kontrolü
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                    continue // Retry
                }

                let decoded = try JSONDecoder().decode(WidgetExchangeResponse.self, from: data)

                let targets: [(code: String, flag: String, name: String, symbol: String)] = [
                    ("USD", "🇺🇸", "US Dollar", "$"),
                    ("EUR", "🇪🇺", "Euro", "€"),
                    ("GBP", "🇬🇧", "British Pound", "£"),
                ]

                let items: [CurrencyRateEntry.CurrencyRateItem] = targets.compactMap { target in
                    guard let foreignRate = decoded.rates[target.code], foreignRate > 0 else { return nil }
                    let tryPerUnit = 1.0 / foreignRate
                    return CurrencyRateEntry.CurrencyRateItem(
                        code: target.code,
                        flag: target.flag,
                        name: target.name,
                        rate: tryPerUnit,
                        symbol: target.symbol
                    )
                }

                if !items.isEmpty {
                    return CurrencyRateEntry(date: .now, items: items, isPlaceholder: false)
                }
            } catch {
                // Son deneme değilse tekrar dene
                if attempt < maxRetries { continue }
            }
        }

        // Tüm denemeler başarısız olursa örnek veriyi göster
        return CurrencyRateEntry(date: .now, items: Self.sampleItems, isPlaceholder: false)
    }

    // MARK: - Sample Data

    static let sampleItems: [CurrencyRateEntry.CurrencyRateItem] = [
        .init(code: "USD", flag: "🇺🇸", name: "US Dollar", rate: 36.25, symbol: "$"),
        .init(code: "EUR", flag: "🇪🇺", name: "Euro", rate: 38.10, symbol: "€"),
        .init(code: "GBP", flag: "🇬🇧", name: "British Pound", rate: 45.80, symbol: "£"),
    ]
}

// MARK: - Minimal API Response

private struct WidgetExchangeResponse: Codable {
    let rates: [String: Double]
}

// MARK: - Widget View

struct DovizWidgetView: View {
    let entry: CurrencyRateEntry

    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(WidgetTheme.accent)
                Text("Döviz Kurları")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(WidgetTheme.textSecondary)
                Spacer()
                Text(entry.date, style: .time)
                    .font(.system(size: 9, weight: .medium).monospacedDigit())
                    .foregroundStyle(WidgetTheme.textTertiary)
            }
            .padding(.bottom, 10)

            // Currency rows
            ForEach(Array(entry.items.enumerated()), id: \.element.id) { index, item in
                currencyRow(item)

                if index < entry.items.count - 1 {
                    Rectangle()
                        .fill(WidgetTheme.divider)
                        .frame(height: 0.5)
                        .padding(.leading, family == .systemSmall ? 32 : 40)
                        .padding(.vertical, family == .systemSmall ? 4 : 6)
                }
            }
        }
        .redacted(reason: entry.isPlaceholder ? .placeholder : [])
    }

    // MARK: - Currency Row

    private func currencyRow(_ item: CurrencyRateEntry.CurrencyRateItem) -> some View {
        HStack(spacing: family == .systemSmall ? 8 : 12) {
            // Flag
            Text(item.flag)
                .font(family == .systemSmall ? .title3 : .title2)

            // Code + name
            VStack(alignment: .leading, spacing: 1) {
                Text(item.code)
                    .font(family == .systemSmall ? .subheadline.weight(.bold) : .headline.weight(.bold))
                    .foregroundStyle(WidgetTheme.textPrimary)

                if family != .systemSmall {
                    Text(item.name)
                        .font(.caption2)
                        .foregroundStyle(WidgetTheme.textTertiary)
                        .lineLimit(1)
                }
            }

            Spacer()

            // Rate
            VStack(alignment: .trailing, spacing: 1) {
                Text(String(format: "%.2f", item.rate))
                    .font(family == .systemSmall
                           ? .subheadline.weight(.bold).monospacedDigit()
                           : .headline.weight(.bold).monospacedDigit())
                    .foregroundStyle(WidgetTheme.accent)

                Text("TRY")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(WidgetTheme.textTertiary)
            }
        }
    }
}

// MARK: - Widget Definition

struct DovizWidget: Widget {
    let kind: String = "DovizWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CurrencyRateProvider()) { entry in
            DovizWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [WidgetTheme.bgPrimary, WidgetTheme.bgSecondary],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
        }
        .configurationDisplayName("Döviz Kurları")
        .description("Güncel döviz kurlarını ana ekranınızdan takip edin.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    DovizWidget()
} timeline: {
    CurrencyRateEntry(date: .now, items: CurrencyRateProvider.sampleItems, isPlaceholder: false)
}

#Preview(as: .systemMedium) {
    DovizWidget()
} timeline: {
    CurrencyRateEntry(date: .now, items: CurrencyRateProvider.sampleItems, isPlaceholder: false)
}
