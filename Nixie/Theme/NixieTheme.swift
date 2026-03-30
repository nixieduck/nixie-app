import SwiftUI

// MARK: - Color Palette

extension Color {
    // Accent — used only for active states and the orb
    static let nixieAccent = Color(hex: "#FF6B2B")

    // Orb colors
    static let orbDeepRed   = Color(hex: "#CC2200")
    static let orbOrange    = Color(hex: "#FF6B2B")
    static let orbAmber     = Color(hex: "#FFAA00")
    static let orbYellow    = Color(hex: "#FFD700")
    static let orbCrimson   = Color(hex: "#8B0000")

    // Light mode
    static let lightBackground   = Color(hex: "#FFFFFF")
    static let lightText         = Color(hex: "#1A1A1A")
    static let lightTextSecond   = Color(hex: "#6B6B6B")
    static let lightSurface      = Color(hex: "#F5F5F5")
    static let lightDivider      = Color(hex: "#E0E0E0")

    // Dark mode
    static let darkBackground    = Color(hex: "#0A0A0A")
    static let darkText          = Color(hex: "#F0F0F0")
    static let darkTextSecond    = Color(hex: "#8A8A8A")
    static let darkSurface       = Color(hex: "#1A1A1A")
    static let darkDivider       = Color(hex: "#2A2A2A")

    // Status
    static let statusOnline      = Color(hex: "#34C759")
    static let statusSlow        = Color(hex: "#FF9500")
    static let statusOffline     = Color(hex: "#FF3B30")

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Adaptive Colors

struct NixieColors {
    let background: Color
    let text: Color
    let textSecondary: Color
    let surface: Color
    let divider: Color

    static func adaptive(for scheme: ColorScheme) -> NixieColors {
        switch scheme {
        case .dark:
            return NixieColors(
                background: .darkBackground,
                text: .darkText,
                textSecondary: .darkTextSecond,
                surface: .darkSurface,
                divider: .darkDivider
            )
        default:
            return NixieColors(
                background: .lightBackground,
                text: .lightText,
                textSecondary: .lightTextSecond,
                surface: .lightSurface,
                divider: .lightDivider
            )
        }
    }
}

// MARK: - Typography

struct NixieFont {
    static let navTitle  = Font.title3.bold()
    static let body      = Font.body
    static let caption   = Font.caption
    static let mono      = Font.system(.body, design: .monospaced)
    static let monoSmall = Font.system(.caption, design: .monospaced)
}

// MARK: - Spacing & Layout

struct NixieLayout {
    static let cornerRadius: CGFloat  = 16
    static let cardPadding: CGFloat   = 16
    static let screenPadding: CGFloat = 20
    static let orbMiniSize: CGFloat   = 44
    static let orbExpandedSize: CGFloat = 120
    static let orbMargin: CGFloat     = 16
    static let sidebarWidth: CGFloat  = 280
}

// MARK: - Shadow

struct NixieShadow {
    static func card(scheme: ColorScheme) -> some ViewModifier {
        ShadowModifier(scheme: scheme)
    }
}

private struct ShadowModifier: ViewModifier {
    let scheme: ColorScheme
    func body(content: Content) -> some View {
        content.shadow(
            color: .black.opacity(scheme == .dark ? 0.3 : 0.06),
            radius: 12, x: 0, y: 4
        )
    }
}
