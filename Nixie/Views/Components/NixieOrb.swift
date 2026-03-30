import SwiftUI

// MARK: - Orb Animation Parameters

private struct OrbParams {
    var noiseSpeed: Double
    var glowPulsePeriod: Double  // seconds
    var glowBrightness: Double   // 0–1
    var scalePulse: Bool
    var spinEffect: Bool
    var rippleEffect: Bool
    var flickerEffect: Bool
    var colors: [Color]

    static let idle = OrbParams(
        noiseSpeed: 0.25,
        glowPulsePeriod: 5.0,
        glowBrightness: 0.7,
        scalePulse: false,
        spinEffect: false,
        rippleEffect: false,
        flickerEffect: false,
        colors: [.orbDeepRed, .orbOrange, .orbAmber, .orbYellow]
    )

    static let listening = OrbParams(
        noiseSpeed: 0.8,
        glowPulsePeriod: 1.5,
        glowBrightness: 1.0,
        scalePulse: true,
        spinEffect: false,
        rippleEffect: false,
        flickerEffect: false,
        colors: [.orbOrange, .orbAmber, .orbYellow, .orbDeepRed]
    )

    static let processing = OrbParams(
        noiseSpeed: 0.5,
        glowPulsePeriod: 0,    // steady
        glowBrightness: 0.9,
        scalePulse: false,
        spinEffect: true,
        rippleEffect: false,
        flickerEffect: false,
        colors: [.orbAmber, .orbOrange, .orbDeepRed, .orbYellow]
    )

    static let speaking = OrbParams(
        noiseSpeed: 1.2,
        glowPulsePeriod: 0.5,
        glowBrightness: 1.0,
        scalePulse: false,
        spinEffect: false,
        rippleEffect: true,
        flickerEffect: true,
        colors: [.orbOrange, .orbYellow, .orbAmber, .orbDeepRed]
    )

    static let error = OrbParams(
        noiseSpeed: 0.15,
        glowPulsePeriod: 2.0,
        glowBrightness: 0.4,
        scalePulse: false,
        spinEffect: false,
        rippleEffect: false,
        flickerEffect: true,
        colors: [.orbCrimson, .orbDeepRed, Color(hex: "#440000"), .orbDeepRed]
    )

    static func forState(_ state: OrbState) -> OrbParams {
        switch state {
        case .idle:       return .idle
        case .listening:  return .listening
        case .processing: return .processing
        case .speaking:   return .speaking
        case .error:      return .error
        }
    }
}

// MARK: - Nixie Orb View

struct NixieOrb: View {
    var state: OrbState = .idle
    var size: CGFloat = NixieLayout.orbMiniSize
    var micLevel: Float = 0.0

    @State private var time: Double = 0

    private var params: OrbParams { OrbParams.forState(state) }

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, sz in
                drawOrb(context: ctx, size: sz, time: t)
            }
            .frame(width: size, height: size)
        }
        .clipShape(Circle())
        .overlay(outerGlow)
        .scaleEffect(scaleFactor)
        .animation(.easeInOut(duration: 0.6), value: state)
    }

    // MARK: - Canvas Drawing

    private func drawOrb(context ctx: GraphicsContext, size: CGSize, time t: Double) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = min(size.width, size.height) / 2

        // Layer 1: Deep background fill
        drawLayer(
            ctx: ctx, center: center, radius: radius,
            innerColor: params.colors[3].opacity(0.9),
            outerColor: params.colors[0].opacity(0.4),
            noiseOffset: 0,
            rotation: t * 0.05,
            blurRadius: radius * 0.3,
            time: t
        )

        // Layer 2: Mid body
        drawLayer(
            ctx: ctx, center: center, radius: radius * 0.85,
            innerColor: params.colors[1].opacity(0.95),
            outerColor: params.colors[2].opacity(0.6),
            noiseOffset: 100,
            rotation: -t * 0.12,
            blurRadius: radius * 0.15,
            time: t
        )

        // Layer 3: Inner hot core
        drawLayer(
            ctx: ctx, center: center, radius: radius * 0.55,
            innerColor: params.colors[2].opacity(1.0),
            outerColor: params.colors[1].opacity(0.8),
            noiseOffset: 200,
            rotation: t * 0.2,
            blurRadius: radius * 0.08,
            time: t
        )

        // Layer 4: Bright highlight spot (noise displaced)
        let noiseX = PerlinNoise.noise(t * params.noiseSpeed * 0.3, 0.5) * Double(radius) * 0.25
        let noiseY = PerlinNoise.noise(0.5, t * params.noiseSpeed * 0.3) * Double(radius) * 0.25
        let highlightCenter = CGPoint(x: center.x + noiseX, y: center.y + noiseY)

        var highlightCtx = ctx
        highlightCtx.blendMode = .plusLighter
        let highlightGrad = Gradient(colors: [
            Color.orbYellow.opacity(0.8),
            Color.orbAmber.opacity(0.3),
            Color.clear
        ])
        let highlight = RadialGradient(
            gradient: highlightGrad,
            center: UnitPoint(
                x: highlightCenter.x / size.width,
                y: highlightCenter.y / size.height
            ),
            startRadius: 0,
            endRadius: radius * 0.3
        )
        highlightCtx.fill(
            Path(ellipseIn: CGRect(
                x: highlightCenter.x - radius * 0.3,
                y: highlightCenter.y - radius * 0.3,
                width: radius * 0.6,
                height: radius * 0.6
            )),
            with: .linearGradient(
                Gradient(colors: [Color.orbYellow.opacity(0.9), Color.clear]),
                startPoint: highlightCenter,
                endPoint: CGPoint(x: highlightCenter.x + radius * 0.3, y: highlightCenter.y + radius * 0.3)
            )
        )

        // Ripple rings (speaking state)
        if params.rippleEffect {
            let ripplePhase = t.truncatingRemainder(dividingBy: 1.0)
            let rippleRadius = radius * (0.8 + ripplePhase * 0.5)
            let rippleOpacity = (1.0 - ripplePhase) * 0.5
            var rippleCtx = ctx
            rippleCtx.stroke(
                Path(ellipseIn: CGRect(
                    x: center.x - rippleRadius,
                    y: center.y - rippleRadius,
                    width: rippleRadius * 2,
                    height: rippleRadius * 2
                )),
                with: .color(Color.nixieAccent.opacity(rippleOpacity)),
                lineWidth: 1.5
            )
        }
    }

    private func drawLayer(
        ctx: GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        innerColor: Color,
        outerColor: Color,
        noiseOffset: Double,
        rotation: Double,
        blurRadius: CGFloat,
        time t: Double
    ) {
        let segments = 48
        var path = Path()
        let noiseAmplitude = radius * CGFloat(0.12 + Double(micLevel) * 0.3)

        for i in 0...segments {
            let baseAngle = Double(i) / Double(segments) * .pi * 2
            let rotatedAngle = baseAngle + rotation

            let displacement = PerlinNoise.displacement(
                angle: baseAngle + noiseOffset,
                time: t,
                speed: params.noiseSpeed,
                amplitude: 1.0
            )
            let r = radius + CGFloat(displacement) * noiseAmplitude

            let x = center.x + r * CGFloat(cos(rotatedAngle))
            let y = center.y + r * CGFloat(sin(rotatedAngle))

            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else       { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.closeSubpath()

        let grad = RadialGradient(
            gradient: Gradient(colors: [innerColor, outerColor, Color.clear]),
            center: UnitPoint(x: center.x / (radius * 2 + 20), y: center.y / (radius * 2 + 20)),
            startRadius: 0,
            endRadius: radius
        )

        var blurredCtx = ctx
        blurredCtx.addFilter(.blur(radius: blurRadius))
        blurredCtx.fill(path, with: .color(innerColor.opacity(0.6)))
        ctx.fill(path, with: .radialGradient(
            Gradient(colors: [innerColor, outerColor]),
            center: CGPoint(x: center.x / (radius * 2), y: center.y / (radius * 2)),
            startRadius: 0,
            endRadius: radius
        ))
    }

    // MARK: - Outer Glow

    private var outerGlow: some View {
        Circle()
            .fill(Color.clear)
            .shadow(color: Color.nixieAccent.opacity(glowOpacity * 0.8), radius: size * 0.15)
            .shadow(color: Color.orbAmber.opacity(glowOpacity * 0.5),    radius: size * 0.25)
            .shadow(color: Color.orbOrange.opacity(glowOpacity * 0.3),   radius: size * 0.40)
            .shadow(color: Color.orbDeepRed.opacity(glowOpacity * 0.2),  radius: size * 0.60)
            .allowsHitTesting(false)
    }

    private var glowOpacity: Double {
        let base = params.glowBrightness
        if params.flickerEffect {
            // Flicker: use time to modulate — deterministic enough for animation
            let flicker = PerlinNoise.noise(Date().timeIntervalSinceReferenceDate * 3, 42) * 0.3
            return max(0.1, base + flicker)
        }
        if params.glowPulsePeriod > 0 {
            let phase = Date().timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: params.glowPulsePeriod)
            let pulse = sin(phase / params.glowPulsePeriod * .pi * 2) * 0.25
            return base + pulse
        }
        return base
    }

    private var scaleFactor: CGFloat {
        guard params.scalePulse else { return 1.0 }
        let phase = Date().timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.5)
        let pulse = sin(phase / 1.5 * .pi * 2) * 0.025
        return CGFloat(1.0 + pulse)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 40) {
        HStack(spacing: 30) {
            NixieOrb(state: .idle,       size: 80)
            NixieOrb(state: .listening,  size: 80)
            NixieOrb(state: .processing, size: 80)
        }
        HStack(spacing: 30) {
            NixieOrb(state: .speaking,   size: 80)
            NixieOrb(state: .error,      size: 80)
        }
        NixieOrb(state: .idle, size: 120)
    }
    .padding()
    .background(Color.darkBackground)
}
