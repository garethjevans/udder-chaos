import SwiftData
import SwiftUI

struct BabyWeightFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let reading: BabyWeightReading?

    @State private var unit: WeightUnit
    @State private var kilograms: String
    @State private var pounds: String
    @State private var ounces: String
    @State private var recordedAt: Date
    @State private var notes: String

    init(reading: BabyWeightReading? = nil) {
        self.reading = reading
        let unit = reading?.preferredUnit ?? .kilograms
        let imperial = BabyWeightConversion.poundsAndOunces(fromGrams: reading?.grams ?? 0)
        _unit = State(initialValue: unit)
        _kilograms = State(initialValue: reading.map { Self.decimal($0.kilograms, places: 3) } ?? "")
        _pounds = State(initialValue: reading.map { _ in String(imperial.pounds) } ?? "")
        _ounces = State(initialValue: reading.map { _ in Self.decimal(imperial.ounces, places: 1) } ?? "")
        _recordedAt = State(initialValue: reading?.recordedAt ?? .now)
        _notes = State(initialValue: reading?.notes ?? "")
    }

    private var weightInGrams: Double? {
        switch unit {
        case .kilograms:
            guard let value = number(from: kilograms), value > 0 else { return nil }
            return BabyWeightConversion.grams(kilograms: value)
        case .poundsAndOunces:
            guard let poundsValue = number(from: pounds), poundsValue >= 0,
                  let ouncesValue = number(from: ounces), ouncesValue >= 0, ouncesValue < 16 else {
                return nil
            }
            let grams = BabyWeightConversion.grams(pounds: poundsValue, ounces: ouncesValue)
            return grams > 0 ? grams : nil
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Weight") {
                    Picker("Unit", selection: $unit) {
                        ForEach(WeightUnit.allCases) { unit in
                            Text(unit.title).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)

                    if unit == .kilograms {
                        TextField("Kilograms", text: $kilograms)
                            .keyboardType(.decimalPad)
                    } else {
                        HStack {
                            TextField("Pounds", text: $pounds)
                                .keyboardType(.numberPad)
                            Text("lb").foregroundStyle(.secondary)
                            TextField("Ounces", text: $ounces)
                                .keyboardType(.decimalPad)
                            Text("oz").foregroundStyle(.secondary)
                        }
                    }
                }

                DatePicker("Recorded", selection: $recordedAt)

                Section("Optional") {
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(reading == nil ? "Record Weight" : "Edit Weight")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(weightInGrams == nil)
                }
            }
        }
    }

    private func save() {
        guard let grams = weightInGrams else { return }
        if let reading {
            reading.grams = grams
            reading.recordedAt = recordedAt
            reading.notes = notes
            reading.preferredUnit = unit
        } else {
            modelContext.insert(BabyWeightReading(
                grams: grams,
                recordedAt: recordedAt,
                notes: notes,
                preferredUnit: unit
            ))
        }
        dismiss()
    }

    private func number(from text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: "."))
    }

    private static func decimal(_ value: Double, places: Int) -> String {
        String(format: "%.*f", places, value)
            .replacingOccurrences(of: #"\.?0+$"#, with: "", options: .regularExpression)
    }
}
