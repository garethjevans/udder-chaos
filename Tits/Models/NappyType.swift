import Foundation

enum NappyType: String, Codable, CaseIterable, Identifiable {
    case wet
    case dirty
    case both

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var systemImage: String {
        switch self {
        case .wet: "drop.fill"
        case .dirty: "leaf.fill"
        case .both: "drop.triangle.fill"
        }
    }
}
