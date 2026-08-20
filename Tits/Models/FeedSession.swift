import Foundation
import SwiftData

@Model
final class FeedSession {
    var id: UUID
    var sideRawValue: String
    var startedAt: Date
    var endedAt: Date?
    var notes: String

    init(
        id: UUID = UUID(),
        side: FeedSide,
        startedAt: Date = .now,
        endedAt: Date? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.sideRawValue = side.rawValue
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.notes = notes
    }

    var side: FeedSide {
        get { FeedSide(rawValue: sideRawValue) ?? .left }
        set { sideRawValue = newValue.rawValue }
    }

    var duration: TimeInterval {
        max(0, (endedAt ?? .now).timeIntervalSince(startedAt))
    }

    var isActive: Bool { endedAt == nil }
}
