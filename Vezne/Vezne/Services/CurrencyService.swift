//
//  CurrencyService.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import Foundation

// MARK: - Errors

/// Possible errors from the currency service.
enum CurrencyError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Geçersiz istek URL'i."
        case .invalidResponse:
            return "Sunucu beklenmeyen bir yanıt döndürdü."
        case .decodingFailed:
            return "Döviz kuru verileri çözümlenemedi."
        }
    }
}

// MARK: - Protocol (Dependency Injection)

/// Abstracts the network layer so ViewModels can be tested with a mock.
protocol CurrencyServiceProtocol: Sendable {
    func fetchRates(base: String) async throws -> ExchangeRateResponse
    func fetchHistoricalRates(base: String, target: String, from startDate: Date, to endDate: Date) async throws -> [RateDataPoint]
}

// MARK: - Live Implementation

/// Fetches live and historical exchange rates from the Frankfurter public API.
struct CurrencyService: CurrencyServiceProtocol {

    /// Base URL for the Frankfurter API.
    private let baseURL = "https://api.frankfurter.app"
    private let maxRetries = 2

    /// Short timeout session to avoid long "loading" stalls.
    private var session: URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 12
        config.waitsForConnectivity = false
        return URLSession(configuration: config)
    }

    /// Shared date formatter for API date strings (yyyy-MM-dd).
    private static let apiDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    // MARK: - Latest Rates

    /// Fetches the latest exchange rates relative to the given `base` currency.
    func fetchRates(base: String) async throws -> ExchangeRateResponse {
        guard let url = URL(string: "\(baseURL)/latest?from=\(base)") else {
            throw CurrencyError.invalidURL
        }

        var lastError: Error?
        for attempt in 0...maxRetries {
            do {
                var request = URLRequest(url: url)
                request.cachePolicy = .reloadIgnoringLocalCacheData
                let (data, response) = try await session.data(for: request)

                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode)
                else {
                    throw CurrencyError.invalidResponse
                }

                do {
                    return try JSONDecoder().decode(ExchangeRateResponse.self, from: data)
                } catch {
                    throw CurrencyError.decodingFailed
                }
            } catch {
                lastError = error
                if attempt < maxRetries {
                    try? await Task.sleep(nanoseconds: 700_000_000) // 0.7s backoff
                }
            }
        }

        throw lastError ?? CurrencyError.invalidResponse
    }

    // MARK: - Historical Rates

    /// Fetches historical exchange rates between two dates.
    ///
    /// - Parameters:
    ///   - base: Source currency code (e.g., "USD").
    ///   - target: Target currency code (e.g., "TRY").
    ///   - startDate: Beginning of the date range.
    ///   - endDate: End of the date range.
    /// - Returns: An array of `RateDataPoint` sorted chronologically.
    func fetchHistoricalRates(
        base: String,
        target: String,
        from startDate: Date,
        to endDate: Date
    ) async throws -> [RateDataPoint] {
        let startStr = Self.apiDateFormatter.string(from: startDate)
        let endStr   = Self.apiDateFormatter.string(from: endDate)

        guard let url = URL(string: "\(baseURL)/\(startStr)..\(endStr)?from=\(base)&to=\(target)") else {
            throw CurrencyError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode)
        else {
            throw CurrencyError.invalidResponse
        }

        let decoded: HistoricalRateResponse
        do {
            decoded = try JSONDecoder().decode(HistoricalRateResponse.self, from: data)
        } catch {
            throw CurrencyError.decodingFailed
        }

        // Convert the nested dictionary into sorted RateDataPoint array.
        let points: [RateDataPoint] = decoded.rates.compactMap { dateString, currencyDict in
            guard let rate = currencyDict[target],
                  let date = Self.apiDateFormatter.date(from: dateString)
            else { return nil }
            return RateDataPoint(date: date, rate: rate)
        }
        .sorted { $0.date < $1.date }

        return points
    }
}
