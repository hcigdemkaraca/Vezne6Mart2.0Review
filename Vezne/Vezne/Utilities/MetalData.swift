//
//  MetalData.swift
//  DovizDonusturApp
//

import Foundation

// MARK: - Precious Metal Model

/// Represents a tradeable precious metal.
struct PreciousMetal: Identifiable, Hashable, Sendable {
    var id: String { code }

    /// ISO code (e.g. "XAU").
    let code: String

    /// Turkish name (e.g. "Altın").
    let name: String

    /// Emoji icon.
    let icon: String

    /// Brand colour hex.
    let hexColor: String
}

enum GoldProductUnit: String, Sendable {
    case gram
    case piece
}

struct GoldProductOption: Identifiable, Hashable, Sendable {
    var id: String { code }
    let code: String
    let title: String
    let shortTitle: String
    let icon: String
    let gramsPerUnit: Double
    let unit: GoldProductUnit
}

// MARK: - Static Metal Data

enum MetalData {

    /// 1 troy ounce = 31.1035 grams.
    static let troyOunceToGrams: Double = 31.1035

    /// All supported precious metals.
    static let all: [PreciousMetal] = [
        PreciousMetal(code: "XAU", name: "Altın",     icon: "🥇", hexColor: "FFD700"),
        PreciousMetal(code: "XAG", name: "Gümüş",     icon: "🥈", hexColor: "C0C0C0"),
        PreciousMetal(code: "XPT", name: "Platin",     icon: "⚪", hexColor: "E5E4E2"),
        PreciousMetal(code: "XPD", name: "Paladyum",   icon: "🔘", hexColor: "CED0CE"),
    ]

    /// Quick lookup set.
    static let allCodes: Set<String> = Set(all.map(\.code))

    /// Turkish gold products frequently tracked by retail investors.
    static let goldProducts: [GoldProductOption] = [
        GoldProductOption(code: "XAU_CEYREK", title: "Çeyrek Altın", shortTitle: "Çeyrek", icon: "🥇", gramsPerUnit: 1.75, unit: .piece),
        GoldProductOption(code: "XAU_YARIM", title: "Yarım Altın", shortTitle: "Yarım", icon: "🥇", gramsPerUnit: 3.50, unit: .piece),
        GoldProductOption(code: "XAU_TAM", title: "Tam Altın", shortTitle: "Tam", icon: "🥇", gramsPerUnit: 7.00, unit: .piece),
        GoldProductOption(code: "XAU_KULCE", title: "Külçe Altın", shortTitle: "Külçe", icon: "🏅", gramsPerUnit: 1.00, unit: .gram),
        GoldProductOption(code: "XAU_CUMHURIYET", title: "Cumhuriyet Altını", shortTitle: "Cumhuriyet", icon: "🏵️", gramsPerUnit: 7.216, unit: .piece),
    ]

    static let allTrackableCodes: Set<String> = Set(
        all.map(\.code) + goldProducts.map(\.code)
    )

    /// Returns true if the given code is a precious metal.
    static func isMetal(_ code: String) -> Bool { allTrackableCodes.contains(code) }

    /// Finds a metal by code.
    static func metal(for code: String) -> PreciousMetal? {
        all.first { $0.code == code }
    }

    /// Finds a gold product option by synthetic code.
    static func goldProduct(for code: String) -> GoldProductOption? {
        goldProducts.first { $0.code == code }
    }
}
