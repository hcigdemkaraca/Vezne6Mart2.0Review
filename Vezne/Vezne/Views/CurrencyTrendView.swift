//
//  CurrencyTrendView.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 16.02.2026.
//

import SwiftUI
import Charts

struct CurrencyTrendView: View {

    @Bindable var viewModel: CurrencyTrendViewModel
    @State private var selectedDate: Date?

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                selectorCard
                granularityPicker
                chartCard
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .themeBackground()
        .navigationTitle("TL Trend Grafiği")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await viewModel.load() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .task(id: viewModel.taskTrigger) {
            await viewModel.load()
        }
        .sheet(isPresented: $viewModel.showCurrencyPicker) {
            CurrencyListView(
                selectedCurrency: viewModel.selectedCurrency,
                onSelect: viewModel.selectCurrency
            )
        }
    }

    private var selectorCard: some View {
        Button {
            viewModel.showCurrencyPicker = true
        } label: {
            HStack(spacing: 12) {
                Text(viewModel.selectedCurrency.flag)
                    .font(.system(size: 32))
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(viewModel.selectedCurrency.code) / TRY")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("\(viewModel.selectedCurrency.name) · Türk Lirası")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .themeCard(radius: AppTheme.radiusMd)
    }

    private var granularityPicker: some View {
        HStack(spacing: 0) {
            ForEach(CurrencyTrendViewModel.Granularity.allCases) { mode in
                Button {
                    viewModel.granularity = mode
                } label: {
                    Text(mode.rawValue)
                        .font(.subheadline)
                        .fontWeight(viewModel.granularity == mode ? .bold : .medium)
                        .foregroundStyle(viewModel.granularity == mode ? .white : AppTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.granularity == mode
                                ? AnyShapeStyle(AppTheme.accentGradient)
                                : AnyShapeStyle(Color.clear)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                .fill(AppTheme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.radiusSm, style: .continuous)
                        .strokeBorder(AppTheme.border, lineWidth: 0.5)
                )
        )
    }

    @ViewBuilder
    private var chartCard: some View {
        if viewModel.isLoading {
            ProgressView("Veriler yükleniyor…")
                .tint(AppTheme.accent)
                .frame(height: 240)
                .frame(maxWidth: .infinity)
                .themeCard(radius: AppTheme.radiusMd)
        } else if let error = viewModel.errorMessage {
            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.title3)
                    .foregroundStyle(AppTheme.warning)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(height: 240)
            .frame(maxWidth: .infinity)
            .themeCard(radius: AppTheme.radiusMd)
        } else if viewModel.hasData {
            VStack(alignment: .leading, spacing: 10) {
                Text("Değişim (\(viewModel.granularity.rawValue))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)

                if let selectedPoint {
                    HStack {
                        Text(selectedPoint.date, format: .dateTime.day().month(.wide).year())
                            .font(.caption.weight(.medium))
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                        Text(viewModel.formatTRY(selectedPoint.rate))
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(AppTheme.accent)
                    }
                    .padding(.horizontal, 4)
                }

                Chart(viewModel.dataPoints) { point in
                    LineMark(
                        x: .value("Tarih", point.date),
                        y: .value("Kur", point.rate)
                    )
                    .foregroundStyle(AppTheme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Tarih", point.date),
                        y: .value("Kur", point.rate)
                    )
                    .foregroundStyle(
                        .linearGradient(
                            colors: [AppTheme.accent.opacity(0.30), AppTheme.accent.opacity(0.03)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    if let selectedDate,
                       Calendar.current.isDate(point.date, equalTo: selectedDate, toGranularity: .day) {
                        RuleMark(x: .value("Seçili", point.date))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4]))
                            .foregroundStyle(AppTheme.accent.opacity(0.7))

                        PointMark(
                            x: .value("Seçili", point.date),
                            y: .value("Kur", point.rate)
                        )
                        .symbolSize(58)
                        .foregroundStyle(AppTheme.accent)
                    }
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .chartXAxis {
                    switch viewModel.granularity {
                    case .monthly:
                        AxisMarks(values: monthlyAxisDates) { value in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.2))
                                .foregroundStyle(AppTheme.divider)
                            AxisValueLabel {
                                if let date = value.as(Date.self) {
                                    Text(date, format: .dateTime.month(.abbreviated).year(.twoDigits))
                                }
                            }
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textTertiary)
                        }
                    case .yearly:
                        AxisMarks(values: yearlyAxisDates) { value in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.2))
                                .foregroundStyle(AppTheme.divider)
                            AxisValueLabel {
                                if let date = value.as(Date.self) {
                                    Text(date, format: .dateTime.year(.twoDigits))
                                }
                            }
                            .font(.caption2)
                            .foregroundStyle(AppTheme.textTertiary)
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .trailing, values: .automatic(desiredCount: 5)) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.2))
                            .foregroundStyle(AppTheme.divider)
                        AxisValueLabel {
                            if let rate = value.as(Double.self) {
                                Text(viewModel.formatRate(rate))
                            }
                        }
                        .foregroundStyle(AppTheme.textTertiary)
                    }
                }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle()
                            .fill(Color.clear)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        let origin = geo[proxy.plotAreaFrame].origin
                                        let xPosition = value.location.x - origin.x
                                        guard xPosition >= 0, xPosition <= proxy.plotAreaSize.width,
                                              let date: Date = proxy.value(atX: xPosition) else {
                                            return
                                        }
                                        selectedDate = nearestDate(to: date)
                                    }
                            )
                    }
                }
                .frame(height: 230)
            }
            .padding()
            .themeCard(radius: AppTheme.radiusMd)
        }
    }

    private var monthlyAxisDates: [Date] {
        // Show every 2 months to prevent overlapping labels.
        let points = viewModel.dataPoints.map(\.date)
        guard points.count > 6 else { return points }

        var result = points.enumerated().compactMap { index, date in
            index.isMultiple(of: 2) ? date : nil
        }
        if let last = points.last, result.last != last {
            result.append(last)
        }
        return result
    }

    private var yearlyAxisDates: [Date] {
        // Yearly view uses 6-month points; label only every 12 months for readability.
        let points = viewModel.dataPoints.map(\.date)
        guard points.count > 8 else { return points }

        var result = points.enumerated().compactMap { index, date in
            index.isMultiple(of: 2) ? date : nil
        }
        if let last = points.last, result.last != last {
            result.append(last)
        }
        return result
    }

    private var selectedPoint: RateDataPoint? {
        guard let selectedDate else { return nil }
        return viewModel.dataPoints.first {
            Calendar.current.isDate($0.date, equalTo: selectedDate, toGranularity: .day)
        }
    }

    private func nearestDate(to date: Date) -> Date? {
        guard let nearest = viewModel.dataPoints.min(by: {
            abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date))
        }) else { return nil }
        return nearest.date
    }
}

