import Charts
import SwiftData
import SwiftUI

struct BloodPressureTrendsView: View {
    @Query(sort: \BloodPressureReading.recordedAt) private var readings: [BloodPressureReading]
    @State private var selectedRange = BloodPressureRange.thirtyDays

    private var visibleReadings: [BloodPressureReading] {
        BloodPressureTrend.readings(from: readings, range: selectedRange)
    }

    private var pulseReadings: [BloodPressureReading] {
        visibleReadings.filter { $0.pulse != nil }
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

                    if visibleReadings.isEmpty {
                        ContentUnavailableView(
                            "No blood pressure readings",
                            systemImage: "heart.text.square",
                            description: Text("Record a reading from the Home tab to see trends here.")
                        )
                        .frame(minHeight: 360)
                    } else {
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

                        Text("Showing \(visibleReadings.count) reading\(visibleReadings.count == 1 ? "" : "s")")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .background(AppTheme.background)
            .navigationTitle("BP Trends")
        }
    }

    private var pressureDomain: ClosedRange<Double> {
        let values = visibleReadings.flatMap { [Double($0.systolic), Double($0.diastolic)] }
        return paddedDomain(for: values, minimumPadding: 10)
    }

    private var pulseDomain: ClosedRange<Double> {
        paddedDomain(for: pulseReadings.compactMap { $0.pulse.map(Double.init) }, minimumPadding: 5)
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
