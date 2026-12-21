import AppKit
import SwiftUI
import StorageCore

/// Colors of the app, taken from the icon: teal for the accent, the icon's yellow slice for space
/// that comes back. Each color has a light and a dark value.
enum Palette {
    /// Same values as AccentColor in Assets.xcassets, which colors the sidebar selection.
    static let accent = dynamic(light: 0x16807A, dark: 0x3FC1B0)
    /// Space you get back. Used sparingly, like the lifted slice in the icon.
    static let freed = dynamic(light: 0xA86F00, dark: 0xFFD66B)

    static let cache = dynamic(light: 0x1E9A6E, dark: 0x4CD3A0)
    static let rebuildable = dynamic(light: 0xD9700F, dark: 0xF5A54A)
    static let userData = dynamic(light: 0xD4434C, dark: 0xF2686A)

    static let warning = rebuildable
    static let failure = userData

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return rgb(isDark ? dark : light)
        })
    }

    private static func rgb(_ hex: UInt32) -> NSColor {
        NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1)
    }
}

extension RiskLevel {
    var color: Color {
        switch self {
        case .cache: Palette.cache
        case .rebuildable: Palette.rebuildable
        case .userData: Palette.userData
        }
    }
}
