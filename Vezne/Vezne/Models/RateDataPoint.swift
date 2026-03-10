//
//  RateDataPoint.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Chart Data Point

/// A single data point for the historical rate chart.
struct RateDataPoint: Identifiable, Sendable {
    let id = UUID()
    let date: Date
    let rate: Double
}

// MARK: - Time Period

/// Selectable time ranges for the historical chart.
enum TimePeriod: String, CaseIterable, Identifiable {
    case oneWeek   = "H"
    case oneMonth  = "A"
    case threeMonths = "3A"
    case sixMonths = "6A"
    case oneYear   = "Y"
    case twoYears  = "2Y"

    var id: String { rawValue }

    /// Label displayed in the segmented picker.
    var displayName: String { rawValue }

    /// How many calendar days this period covers.
    var days: Int {
        switch self {
        case .oneWeek:     return 7
        case .oneMonth:    return 30
        case .threeMonths: return 90
        case .sixMonths:   return 180
        case .oneYear:     return 365
        case .twoYears:    return 730
        }
    }

    /// The start date computed from today.
    var startDate: Date {
        Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
    }
}
