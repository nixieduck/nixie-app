import Foundation

// MARK: - Simplex Noise (2D)
// Used to drive organic fluid motion in the Nixie orb.

struct PerlinNoise {

    private static let perm: [Int] = {
        var p = Array(0..<256)
        p.shuffle()
        return p + p
    }()

    // Returns a value in [-1, 1]
    static func noise(_ x: Double, _ y: Double) -> Double {
        let xi = Int(floor(x)) & 255
        let yi = Int(floor(y)) & 255
        let xf = x - floor(x)
        let yf = y - floor(y)

        let u = fade(xf)
        let v = fade(yf)

        let aa = perm[perm[xi] + yi]
        let ab = perm[perm[xi] + yi + 1]
        let ba = perm[perm[xi + 1] + yi]
        let bb = perm[perm[xi + 1] + yi + 1]

        let x1 = lerp(grad(aa, xf, yf),       grad(ba, xf - 1, yf),       u)
        let x2 = lerp(grad(ab, xf, yf - 1),   grad(bb, xf - 1, yf - 1),   u)

        return lerp(x1, x2, v)
    }

    // Fractional Brownian Motion — multiple octaves for richer motion
    static func fbm(_ x: Double, _ y: Double, octaves: Int = 4) -> Double {
        var value = 0.0
        var amplitude = 0.5
        var frequency = 1.0
        var max = 0.0

        for _ in 0..<octaves {
            value += noise(x * frequency, y * frequency) * amplitude
            max += amplitude
            amplitude *= 0.5
            frequency *= 2.0
        }

        return value / max
    }

    private static func fade(_ t: Double) -> Double {
        t * t * t * (t * (t * 6 - 15) + 10)
    }

    private static func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double {
        a + t * (b - a)
    }

    private static func grad(_ hash: Int, _ x: Double, _ y: Double) -> Double {
        switch hash & 3 {
        case 0: return  x + y
        case 1: return -x + y
        case 2: return  x - y
        case 3: return -x - y
        default: return 0
        }
    }
}

// MARK: - Noise-driven displacement helper

extension PerlinNoise {
    /// Returns a 2D displacement vector for a point on the orb surface.
    /// - Parameters:
    ///   - angle: Angle in radians around the orb edge
    ///   - time: Current animation time (drives motion)
    ///   - speed: How fast the noise evolves (state-dependent)
    ///   - amplitude: Maximum displacement in normalized units [0,1]
    static func displacement(angle: Double, time: Double, speed: Double, amplitude: Double) -> Double {
        let nx = cos(angle) * 0.5 + time * speed
        let ny = sin(angle) * 0.5 + time * speed * 0.7
        return fbm(nx, ny) * amplitude
    }
}
