import SwiftData
import SwiftUI

struct ManualFeedFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let feed: FeedSession?

    @State private var side: FeedSide
    @State private var startedAt: Date
    @State private var endedAt: Date
    @State private var notes: String

    init(feed: FeedSession? = nil) {
        self.feed = feed
        _side = State(initialValue: feed?.side ?? .left)
        _startedAt = State(initialValue: feed?.startedAt ?? Date().addingTimeInterval(-15 * 60))
        _endedAt = State(initialValue: feed?.endedAt ?? Date())
        _notes = State(initialValue: feed?.notes ?? "")
    }

    private var isValid: Bool { endedAt > startedAt }

    var body: some View {
        NavigationStack {
            Form {
                Section("Side") {
                    Picker("Side", selection: $side) {
                        ForEach(FeedSide.allCases) { side in
                            Text(side.title).tag(side)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Timing") {
                    DatePicker("Started", selection: $startedAt)
                    DatePicker("Finished", selection: $endedAt)

                    if !isValid {
                        Text("The finish time must be after the start time.")
                            .foregroundStyle(AppTheme.bloodPressure)
                    }
                }

                Section("Optional") {
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(feed == nil ? "Add Feed" : "Edit Feed")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!isValid)
                }
            }
        }
    }

    private func save() {
        guard isValid else { return }
        if let feed {
            feed.side = side
            feed.startedAt = startedAt
            feed.endedAt = endedAt
            feed.notes = notes
            feed.pausedAt = nil
            feed.accumulatedPausedDuration = min(
                feed.accumulatedPausedDuration,
                endedAt.timeIntervalSince(startedAt)
            )
        } else {
            modelContext.insert(FeedSession(
                side: side,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes
            ))
        }
        dismiss()
    }
}
