import SwiftData
import SwiftUI

struct BloodPressureFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let reading: BloodPressureReading?

    @State private var systolic: String
    @State private var diastolic: String
    @State private var pulse: String
    @State private var recordedAt: Date
    @State private var notes: String

    init(reading: BloodPressureReading? = nil) {
        self.reading = reading
        _systolic = State(initialValue: reading.map { String($0.systolic) } ?? "")
        _diastolic = State(initialValue: reading.map { String($0.diastolic) } ?? "")
        _pulse = State(initialValue: reading?.pulse.map(String.init) ?? "")
        _recordedAt = State(initialValue: reading?.recordedAt ?? Date())
        _notes = State(initialValue: reading?.notes ?? "")
    }

    private var validValues: (systolic: Int, diastolic: Int)? {
        guard let systolicValue = Int(systolic), systolicValue > 0,
              let diastolicValue = Int(diastolic), diastolicValue > 0 else {
            return nil
        }
        return (systolicValue, diastolicValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Reading (mmHg)") {
                    TextField("Systolic", text: $systolic)
                        .keyboardType(.numberPad)
                    TextField("Diastolic", text: $diastolic)
                        .keyboardType(.numberPad)
                    TextField("Pulse (optional, bpm)", text: $pulse)
                        .keyboardType(.numberPad)
                }

                DatePicker("Recorded", selection: $recordedAt)
                TextField("Notes", text: $notes, axis: .vertical)
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(reading == nil ? "Blood Pressure" : "Edit Blood Pressure")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(validValues == nil)
                }
            }
        }
    }

    private func save() {
        guard let values = validValues else { return }
        if let reading {
            reading.systolic = values.systolic
            reading.diastolic = values.diastolic
            reading.pulse = Int(pulse)
            reading.recordedAt = recordedAt
            reading.notes = notes
        } else {
            modelContext.insert(BloodPressureReading(
                systolic: values.systolic,
                diastolic: values.diastolic,
                pulse: Int(pulse),
                recordedAt: recordedAt,
                notes: notes
            ))
        }
        dismiss()
    }
}
