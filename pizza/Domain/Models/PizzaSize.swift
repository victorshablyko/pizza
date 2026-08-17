import CoreGraphics
import Foundation

enum PizzaSize: String, CaseIterable, Sendable, Identifiable {
    case small = "S"
    case medium = "M"
    case large = "L"

    var id: String { rawValue }

    /// Pizza image diameter in Figma points (375pt canvas).
    var imageDiameter: CGFloat {
        switch self {
        case .small: 196
        case .medium: 244
        case .large: 274
        }
    }

    var imageTop: CGFloat {
        switch self {
        case .small: 188
        case .medium: 164
        case .large: 149
        }
    }
}
