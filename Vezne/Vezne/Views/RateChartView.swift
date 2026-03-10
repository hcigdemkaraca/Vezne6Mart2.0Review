//
//  RateChartView.swift
//  DovizDonusturApp
//
//  Created by Hatice Cigdem Karaca on 15.02.2026.
//

import SwiftUI
import Charts

// MARK: - Rate Chart View

/// Renders a line + area chart for historical exchange rate data.
/// Uses the app's accent colors for a vivid dark-mode look.
struct RateChartView: View {

    let dataPoints: [RateDataPoint]

    /// Whether the overall trend is positive (last >= first).
    private var isPositive: Bool {
        guard let first = dataPoints.first?.rate,
              let last  = dataPoints.last?.rate
        else { return true }
        return last >= first
    }

    /// The colour used for the line and fill.
    private var chartColor: Color {
        isPositive ? AppTheme.positive : AppTheme.negative
    }

    /// Minimum rate in the data set (used for area fill baseline).
    private var minRate: Double {
        (dataPoints.map(\.rate).min() ?? 0) * 0.999
    }

    var body: some View {
        Chart(dataPoints) { point in
            // Gradient area fill
            AreaMark(
                x: .value("Tarih", point.date),
                yStart: .value("Min", minRate),
                yEnd: .value("Kur", point.rate)
            )
            .foregroundStyle(
                .linearGradient(
                    colors: [chartColor.opacity(0.3), chartColor.opacity(0.02)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .interpolationMethod(.catmullRom)

            // Main line
            LineMark(
                x: .value("Tarih", point.date),
                y: .value("Kur", point.rate)
            )
            .foregroundStyle(chartColor)
            .lineStyle(StrokeStyle(lineWidth: 2.5))
            .interpolationMethod(.catmullRom)
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.2))
                    .foregroundStyle(AppTheme.divider)
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    .foregroundStyle(AppTheme.textTertiary)
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 5)) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.2))
                    .foregroundStyle(AppTheme.divider)
                AxisValueLabel()
                    .foregroundStyle(AppTheme.textTertiary)
            }
        }
        .chartPlotStyle { plot in
            plot.background(Color.clear)
        }
        .frame(height: 220)
        .padding(.vertical, 4)
    }
}
