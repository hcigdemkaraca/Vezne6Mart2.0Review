//
//  MarketDetectiveViewModel.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import Foundation
import Observation

// MARK: - Unit Type

enum UnitType: String, CaseIterable, Identifiable {
    case gram = "Gram"
    case kg = "KG"
    case ml = "mL"
    case litre = "Litre"
    case adet = "Adet"

    var id: String { rawValue }

    var perUnitLabel: String {
        switch self {
        case .gram:  return "TL/g"
        case .kg:    return "TL/kg"
        case .ml:    return "TL/mL"
        case .litre: return "TL/L"
        case .adet:  return "TL/adet"
        }
    }

    /// Normalizes quantity to the base unit (gram for weight, mL for volume, 1 for count).
    func normalizedAmount(_ value: Double) -> Double {
        switch self {
        case .kg:    return value * 1000
        case .litre: return value * 1000
        default:     return value
        }
    }

    var normalizedUnitLabel: String {
        switch self {
        case .kg, .gram:    return "TL/g"
        case .ml, .litre:   return "TL/mL"
        case .adet:         return "TL/adet"
        }
    }
}

// MARK: - Comparison Result

struct ComparisonResult {
    let cheaperProduct: String
    let unitPriceA: Double
    let unitPriceB: Double
    let percentDifference: Double
    let savingsPerUnit: Double
    let normalizedUnit: String
    /// Total absolute savings between the two products.
    let totalSavings: Double
    let cryptoTwist: String
}

// MARK: - ViewModel

@Observable
final class MarketDetectiveViewModel {

    // MARK: - Product A

    var priceA: String = ""
    var amountA: String = ""
    var unitA: UnitType = .gram

    // MARK: - Product B

    var priceB: String = ""
    var amountB: String = ""
    var unitB: UnitType = .gram

    // MARK: - Result

    var result: ComparisonResult?
    var errorMessage: String?

    // MARK: - Crypto

    /// Approximate Dogecoin price in TRY (updated on compare if possible).
    private var dogePriceTRY: Double = 8.0

    private let cryptoService: CryptoServiceProtocol
    private let currencyService = CurrencyService()

    init(cryptoService: CryptoServiceProtocol = CryptoService()) {
        self.cryptoService = cryptoService
    }

    // MARK: - Actions

    func compare() {
        errorMessage = nil
        result = nil

        guard let pA = parseNumber(priceA), pA > 0,
              let qA = parseNumber(amountA), qA > 0 else {
            errorMessage = "Ürün A için geçerli fiyat ve miktar girin."
            return
        }

        guard let pB = parseNumber(priceB), pB > 0,
              let qB = parseNumber(amountB), qB > 0 else {
            errorMessage = "Ürün B için geçerli fiyat ve miktar girin."
            return
        }

        let normA = unitA.normalizedAmount(qA)
        let normB = unitB.normalizedAmount(qB)

        let unitCostA = pA / normA
        let unitCostB = pB / normB

        let cheaper = unitCostA <= unitCostB ? "Ürün A" : "Ürün B"
        let minCost = min(unitCostA, unitCostB)
        let maxCost = max(unitCostA, unitCostB)
        let pctDiff = ((maxCost - minCost) / maxCost) * 100
        let savings = maxCost - minCost
        let totalSav = abs(pA - pB)

        let dogeCount = totalSav > 0 ? Int(totalSav / dogePriceTRY) : 0
        let twist: String
        if totalSav >= dogePriceTRY {
            twist = "Bu farkla yaklaşık \(dogeCount) adet Dogecoin alabilirdin! 🐶"
        } else if totalSav > 0 {
            twist = "Küçük tasarruflar bile büyük yatırımlara dönüşür! 🚀"
        } else {
            twist = ""
        }

        let normalizedUnit = unitA.normalizedUnitLabel

        result = ComparisonResult(
            cheaperProduct: cheaper,
            unitPriceA: unitCostA,
            unitPriceB: unitCostB,
            percentDifference: pctDiff,
            savingsPerUnit: savings,
            normalizedUnit: normalizedUnit,
            totalSavings: totalSav,
            cryptoTwist: twist
        )
    }

    func fetchLatestDogePrice() async {
        do {
            let prices = try await cryptoService.fetchPrices(ids: "dogecoin")
            if let dogeUSD = prices["dogecoin"] {
                let response = try await currencyService.fetchRates(base: "USD")
                if let tryRate = response.rates["TRY"] {
                    dogePriceTRY = dogeUSD * tryRate
                }
            }
        } catch {
            // Keep the fallback value
        }
    }

    func reset() {
        priceA = ""
        amountA = ""
        unitA = .gram
        priceB = ""
        amountB = ""
        unitB = .gram
        result = nil
        errorMessage = nil
    }

    // MARK: - Helpers

    private func parseNumber(_ text: String) -> Double? {
        let cleaned = text
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        return Double(cleaned)
    }
}
