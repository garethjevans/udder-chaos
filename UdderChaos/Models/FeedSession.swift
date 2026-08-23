import Foundation
import SwiftData

@Model
final class FeedSession {
    var id: UUID
    var sideRawValue: String
    var startedAt: Date
    var endedAt: Date?
    var notes: String
    var pausedAt: Date?
    var accumulatedPausedDuration: TimeInterval = 0

    init(
        id: UUID = UUID(),
        side: FeedSide,
        startedAt: Date = .now,
        endedAt: Date? = nil,
        notes: String = "",
        pausedAt: Date? = nil,
        accumulatedPausedDuration: TimeInterval = 0
    ) {
        self.id = id
        self.sideRawValue = side.rawValue
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.notes = notes
        self.pausedAt = pausedAt
        self.accumulatedPausedDuration = accumulatedPausedDuration
    }

    var side: FeedSide {
        get { FeedSide(rawValue: sideRawValue) ?? .left }
        set { sideRawValue = newValue.rawValue }
    }

    var duration: TimeInterval {
        duration(at: .now)
    }

    var isActive: Bool { endedAt == nil }
    var isPaused: Bool { isActive && pausedAt != nil }

    func duration(at date: Date) -> TimeInterval {
        let endpoint = endedAt ?? pausedAt ?? date
        return max(0, endpoint.timeIntervalSince(startedAt) - accumulatedPausedDuration)
    }

    func pause(at date: Date = .now) {
        guard isActive, pausedAt == nil else { return }
        pausedAt = date
    }

    func resume(at date: Date = .now) {
        guard isActive, let pausedAt else { return }
        accumulatedPausedDuration += max(0, date.timeIntervalSince(pausedAt))
        self.pausedAt = nil
    }

    func stop(at date: Date = .now) {
        guard isActive else { return }
        if pausedAt != nil { resume(at: date) }
        endedAt = date
    }
}
