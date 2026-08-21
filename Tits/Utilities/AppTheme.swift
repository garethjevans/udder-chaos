import SwiftUI
import UIKit

enum AppTheme {
    static let background = adaptive(light: 0xFFF9EF, dark: 0x17151A)
    static let card = adaptive(light: 0xFFFDF8, dark: 0x242027)
    static let primary = adaptive(light: 0x633C68, dark: 0xC9A5CE)
    static let accent = adaptive(light: 0xE7865B, dark: 0xF0A17D)
    static let primaryText = adaptive(light: 0x302A2D, dark: 0xFFF7EC)
    static let secondaryText = adaptive(light: 0x71686C, dark: 0xBEB2B9)
    static let border = adaptive(light: 0xE8DED2, dark: 0x493E4A)
    static let leftFeed = adaptive(light: 0x7A4E80, dark: 0xC9A5CE)
    static let rightFeed = adaptive(light: 0xD97850, dark: 0xF0A17D)
    static let medication = adaptive(light: 0x64866E, dark: 0x8FBA9A)
    static let bloodPressure = adaptive(light: 0xB7534F, dark: 0xED8580)
    static let nappy = adaptive(light: 0xB77932, dark: 0xE2B568)
    static let weight = adaptive(light: 0x3E7882, dark: 0x78B8C1)

    private static func adaptive(light: UInt, dark: UInt) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

private struct ChaosCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(AppTheme.border, lineWidth: 1)
            }
    }
}

extension View {
    func chaosCard() -> some View {
        modifier(ChaosCard())
    }
}
