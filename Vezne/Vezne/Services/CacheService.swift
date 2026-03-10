//
//  CacheService.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Cache Service

/// Persists exchange rates to `UserDefaults` for offline usage.
struct CacheService: Sendable {

    // MARK: - Keys

    private enum Keys {
        static let cachedRates = "cached_exchange_rates"
    }

    // MARK: - Public API

    /// Saves the given rates dictionary and the current timestamp.
    func saveRates(_ rates: [String: Double]) {
        let cached = CachedRates(rates: rates, lastUpdated: .now)
        if let data = try? JSONEncoder().encode(cached) {
            UserDefaults.standard.set(data, forKey: Keys.cachedRates)
        }
    }

    /// Loads previously cached rates from disk.
    /// Returns `nil` if nothing has been cached yet.
    func loadCachedRates() -> CachedRates? {
        guard let data = UserDefaults.standard.data(forKey: Keys.cachedRates) else {
            return nil
        }
        return try? JSONDecoder().decode(CachedRates.self, from: data)
    }

    /// Removes all cached data (useful for testing or a "clear cache" feature).
    func clearCache() {
        UserDefaults.standard.removeObject(forKey: Keys.cachedRates)
    }
}
