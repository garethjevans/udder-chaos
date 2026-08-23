import Charts
import SwiftData
import SwiftUI

struct BloodPressureTrendsView: View {
    @Query(sort: \BloodPressureReading.recordedAt) private var readings: [BloodPressureReading]
    @Query(sort: \BabyWeightReading.recordedAt) private var weightReadings: [BabyWeightReading]
    @State private var selectedRange = BloodPressureRange.thirtyDays
    @State private var weightUnit = WeightUnit.kilograms

    private var visibleReadings: [BloodPressureReading] {
        BloodPressureTrend.readings(from: readings, range: selectedRange)
    }

    private var pulseReadings: [BloodPressureReading] {
        visibleReadings.filter { $0.pulse != nil }
    }

    private var visibleWeights: [BabyWeightReading] {
        guard let start = selectedRange.startDate(relativeTo: .now) else { return weightReadings }
        return weightReadings.filter { $0.recordedAt >= start && $0.recordedAt <= .now }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Picker("Time range", selection: $selectedRange) {
                        ForEach(BloodPressureRange.allCases) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)

                    if visibleReadings.isEmpty && visibleWeights.isEmpty {
                        ContentUnavailableView(
                            "No health readings",
                            systemImage: "chart.xyaxis.line",
                            description: Text("Record blood pressure or baby weight from the Home tab to see trends here.")
                        )
                        .frame(minHeight: 360)
                    } else {
                        if !visibleReadings.isEmpty {
                        chartCard(title: "Blood pressure", unit: "mmHg") {
                            Chart(visibleReadings) { reading in
                                LineMark(
                                    x: .value("Date", reading.recordedAt),
                                    y: .value("Pressure", reading.systolic),
                                    series: .value("Measurement", "Systolic")
                                )
                                .foregroundStyle(by: .value("Measurement", "Systolic"))
                                .symbol(by: .value("Measurement", "Systolic"))

                                LineMark(
                                    x: .value("Date", reading.recordedAt),
                                    y: .value("Pressure", reading.diastolic),
                                    series: .value("Measurement", "Diastolic")
                                )
                                .foregroundStyle(by: .value("Measurement", "Diastolic"))
                                .symbol(by: .value("Measurement", "Diastolic"))
                            }
                            .chartForegroundStyleScale([
                                "Systolic": AppTheme.bloodPressure,
                                "Diastolic": AppTheme.primary
                            ])
                            .chartYScale(domain: pressureDomain)
                        }

                        if !pulseReadings.isEmpty {
                            chartCard(title: "Pulse", unit: "bpm") {
                                Chart(pulseReadings) { reading in
                                    if let pulse = reading.pulse {
                                        LineMark(
                                            x: .value("Date", reading.recordedAt),
                                            y: .value("Pulse", pulse)
                                        )
                                        .foregroundStyle(AppTheme.medication)
                                        .symbol(.circle)
                                    }
                                }
                                .chartYScale(domain: pulseDomain)
                            }
                        }

                        }

                        if !visibleWeights.isEmpty {
                            VStack(spacing: 12) {
                                Picker("Weight unit", selection: $weightUnit) {
                                    ForEach(WeightUnit.allCases) { unit in
                                        Text(unit.title).tag(unit)
                                    }
                                }
                                .pickerStyle(.segmented)

                                chartCard(title: "Baby weight", unit: weightUnit == .kilograms ? "kg" : "lb") {
                                    Chart(visibleWeights) { reading in
                                        LineMark(
                                            x: .value("Date", reading.recordedAt),
                                            y: .value("Weight", chartWeight(reading))
                                        )
                                        .foregroundStyle(AppTheme.weight)
                                        .symbol(.circle)
                                    }
                                    .chartYScale(domain: weightDomain)
                                    .chartYAxis {
                                        AxisMarks(values: .automatic(desiredCount: 5)) { value in
                                            AxisGridLine()
                                            AxisTick()
                                            AxisValueLabel {
                                                if let weight = value.as(Double.self) {
                                                    Text(weightAxisLabel(weight))
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text("Showing \(visibleReadings.count) BP and \(visibleWeights.count) weight readings")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .background(AppTheme.background)
            .navigationTitle("Trends")
        }
    }

    private var pressureDomain: ClosedRange<Double> {
        let values = visibleReadings.flatMap { [Double($0.systolic), Double($0.diastolic)] }
        return paddedDomain(for: values, minimumPadding: 10)
    }

    private var pulseDomain: ClosedRange<Double> {
        paddedDomain(for: pulseReadings.compactMap { $0.pulse.map(Double.init) }, minimumPadding: 5)
    }

    private var weightDomain: ClosedRange<Double> {
        paddedDomain(for: visibleWeights.map(chartWeight), minimumPadding: weightUnit == .kilograms ? 0.1 : 0.25)
    }

    private func chartWeight(_ reading: BabyWeightReading) -> Double {
        weightUnit == .kilograms ? reading.kilograms : reading.pounds
    }

    private func weightAxisLabel(_ weight: Double) -> String {
        if weightUnit == .kilograms {
            return String(format: "%.2f kg", weight)
        }
        return BabyWeightConversion.poundsAndOuncesString(fromPounds: weight)
    }

    private func paddedDomain(for values: [Double], minimumPadding: Double) -> ClosedRange<Double> {
        guard let minimum = values.min(), let maximum = values.max() else { return 0...1 }
        let padding = max((maximum - minimum) * 0.15, minimumPadding)
        return max(0, minimum - padding)...(maximum + padding)
    }

    private func chartCard<Content: View>(
        title: String,
        unit: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.headline)
                Spacer()
                Text(unit).font(.caption).foregroundStyle(.secondary)
            }
            content()
                .frame(height: 240)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 5)) {
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    }
                }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
    }
}
