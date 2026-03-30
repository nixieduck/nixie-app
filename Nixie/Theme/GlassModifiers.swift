import SwiftUI

// MARK: - Glass Card ViewModifier

struct GlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) var scheme

    var cornerRadius: CGFloat = NixieLayout.cornerRadius
    var padding: CGFloat = NixieLayout.cardPadding

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                Color.white.opacity(scheme == .dark ? 0.15 : 0.10),
                                lineWidth: 0.5
                            )
                    }
            }
            .shadow(
                color: .black.opacity(scheme == .dark ? 0.3 : 0.06),
                radius: 12, x: 0, y: 4
            )
    }
}

// MARK: - Glass Surface (lighter, for sidebar/overlays)

struct GlassSurfaceModifier: ViewModifier {
    @Environment(\.colorScheme) var scheme
    var cornerRadius: CGFloat = NixieLayout.cornerRadius

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.regularMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                Color.white.opacity(scheme == .dark ? 0.12 : 0.08),
                                lineWidth: 0.5
                            )
                    }
            }
            .shadow(
                color: .black.opacity(scheme == .dark ? 0.4 : 0.08),
                radius: 20, x: 0, y: 8
            )
    }
}

// MARK: - View Extensions

extension View {
    func glassCard(cornerRadius: CGFloat = NixieLayout.cornerRadius,
                   padding: CGFloat = NixieLayout.cardPadding) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, padding: padding))
    }

    func glassSurface(cornerRadius: CGFloat = NixieLayout.cornerRadius) -> some View {
        modifier(GlassSurfaceModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Orb Glow Background

struct OrbGlowBackground: View {
    var intensity: Double = 0.15

    var body: some View {
        RadialGradient(
            colors: [
                Color.nixieAccent.opacity(intensity),
                Color.orbAmber.opacity(intensity * 0.5),
                Color.clear
            ],
            center: .center,
            startRadius: 0,
            endRadius: 120
        )
        .blur(radius: 40)
        .allowsHitTesting(false)
    }
}
