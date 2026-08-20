import Foundation
import SwiftData

@Model
final class NappyEvent {
    var id: UUID
    var typeRawValue: String
    var changedAt: Date
    var comments: String

    init(
        id: UUID = UUID(),
        type: NappyType,
        changedAt: Date = .now,
        comments: String = ""
    ) {
        self.id = id
        self.typeRawValue = type.rawValue
        self.changedAt = changedAt
        self.comments = comments
    }

    var type: NappyType {
        get { NappyType(rawValue: typeRawValue) ?? .wet }
        set { typeRawValue = newValue.rawValue }
    }
}
