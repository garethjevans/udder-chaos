import Foundation

enum FeedSide: String, Codable, CaseIterable, Identifiable {
    case left
    case right

    var id: Self { self }
    var title: String { rawValue.capitalized }
}
