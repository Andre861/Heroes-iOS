import SwiftUI

/// Full-screen deterministic confetti celebration. Purely Canvas-drawn, so no
/// extra assets or libraries are needed. 1:1 port of ConfettiOverlay.
/// Seeding uses deterministic FNV-1a + SplitMix64 (never String.hashValue).
public struct ConfettiOverlayView: View {
    public var seed: UInt32 = 7
    public var pieceCount: Int = 70

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(seed: UInt32 = 7, pieceCount: Int = 70) {
        self.seed = seed
        self.pieceCount = pieceCount
    }

    private struct Piece {
        let xFraction: Double
        let delay: Double
        let speed: Double
        let size: Double
        let colorIndex: Int
        let spin: Double
        let drift: Double
    }

    private static let palette: [Color] = [
        .heroGold, .heroGreen, .heroRed, .heroSea, .white,
        Color(red: 0xF1 / 255, green: 0x7C / 255, blue: 0xB0 / 255)
    ]

    private var pieces: [Piece] {
        var rng = SplitMix64(seed: UInt64(seed))
        return (0..<pieceCount).map { _ in
            Piece(
                xFraction: rng.nextDouble(),
                delay: rng.nextDouble(),
                speed: 0.55 + rng.nextDouble() * 0.75,
                size: 7 + rng.nextDouble() * 13,
                colorIndex: Int(rng.nextDouble() * Double(Self.palette.count)) % Self.palette.count,
                spin: (rng.nextDouble() - 0.5) * 9,
                drift: (rng.nextDouble() - 0.5) * 0.22
            )
        }
    }

    public var body: some View {
        if reduceMotion {
            Canvas { context, size in
                draw(progress: 0.35, pieces: pieces, in: &context, size: size)
            }
            .accessibilityHidden(true)
        } else {
            TimelineView(.animation(paused: false)) { timeline in
                let elapsed = timeline.date.timeIntervalSinceReferenceDate
                let progress = elapsed.truncatingRemainder(dividingBy: 3.2) / 3.2
                Canvas { context, size in
                    draw(progress: progress, pieces: pieces, in: &context, size: size)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private func draw(progress: Double, pieces: [Piece], in context: inout GraphicsContext, size: CGSize) {
        for piece in pieces {
            let t = ((progress + piece.delay).truncatingRemainder(dividingBy: 1.0)) * piece.speed
            let y = t * Double(size.height)
            let x = Double(size.width) * (piece.xFraction + piece.drift * sin(t * 6.28))
            let scale = 0.7 + 0.3 * cos(t * piece.spin * 3.14)
            let rect = CGRect(
                x: x, y: y,
                width: piece.size * abs(scale),
                height: piece.size
            )
            context.fill(Path(rect), with: .color(Self.palette[piece.colorIndex].opacity(0.92)))
        }
    }

    /// Convenience: deterministic seed from a hero id (FNV-1a 32-bit).
    public static func seed(for heroId: String) -> UInt32 {
        var hash: UInt32 = 2_166_136_261
        for scalar in heroId.unicodeScalars {
            hash ^= UInt32(scalar.value)
            hash = hash &* 16_777_619
        }
        return hash
    }
}

private struct SplitMix64 {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func nextDouble() -> Double {
        Double(nextUInt64() >> 11) / Double(1 << 53)
    }
}
