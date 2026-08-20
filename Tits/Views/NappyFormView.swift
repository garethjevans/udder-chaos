import SwiftData
import SwiftUI

struct NappyFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let event: NappyEvent?

    @State private var type: NappyType
    @State private var changedAt: Date
    @State private var comments: String

    init(event: NappyEvent? = nil) {
        self.event = event
        _type = State(initialValue: event?.type ?? .wet)
        _changedAt = State(initialValue: event?.changedAt ?? Date())
        _comments = State(initialValue: event?.comments ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Nappy") {
                    Picker("Type", selection: $type) {
                        ForEach(NappyType.allCases) { type in
                            Label(type.title, systemImage: type.systemImage)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                DatePicker("Changed", selection: $changedAt)

                Section("Optional") {
                    TextField("Comments", text: $comments, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(event == nil ? "Log Nappy" : "Edit Nappy")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
    }

    private func save() {
        if let event {
            event.type = type
            event.changedAt = changedAt
            event.comments = comments
        } else {
            modelContext.insert(
                NappyEvent(type: type, changedAt: changedAt, comments: comments)
            )
        }
        dismiss()
    }
}
