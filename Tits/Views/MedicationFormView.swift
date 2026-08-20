import SwiftData
import SwiftUI

struct MedicationFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let medication: MedicationEvent?

    @State private var name: String
    @State private var dose: String
    @State private var takenAt: Date
    @State private var notes: String

    init(medication: MedicationEvent? = nil) {
        self.medication = medication
        _name = State(initialValue: medication?.name ?? "")
        _dose = State(initialValue: medication?.dose ?? "")
        _takenAt = State(initialValue: medication?.takenAt ?? Date())
        _notes = State(initialValue: medication?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Medication", text: $name)
                TextField("Dose (for example, 500 mg)", text: $dose)
                DatePicker("Taken", selection: $takenAt)
                TextField("Notes", text: $notes, axis: .vertical)
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(medication == nil ? "Log Medication" : "Edit Medication")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        if let medication {
            medication.name = name
            medication.dose = dose
            medication.takenAt = takenAt
            medication.notes = notes
        } else {
            modelContext.insert(
                MedicationEvent(name: name, dose: dose, takenAt: takenAt, notes: notes)
            )
        }
    }
}
