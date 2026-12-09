import HeroesCore
import SwiftUI

/// A paletted scenery description. Scenery is drawn procedurally with Canvas so
/// the app ships no large bitmaps: it stays tiny, crisp on every screen, and
/// works completely offline. 1:1 port of HeroArtwork.kt.
private struct Palette {
    let skyTop: Color
    let skyBottom: Color
    let hillFar: Color
    let hillNear: Color
    let ground: Color
    let hasSun: Bool
}

private func paletteFor(_ backdrop: Backdrop) -> Palette {
    switch backdrop {
    case .blueMountains:
        return Palette(skyTop: Color(red: 0x6F / 255, green: 0xB3 / 255, blue: 0xD9 / 255),
                       skyBottom: Color(red: 0xBF / 255, green: 0xE3 / 255, blue: 0xF0 / 255),
                       hillFar: Color(red: 0x4A / 255, green: 0x6F / 255, blue: 0xA5 / 255),
                       hillNear: Color(red: 0x2C / 255, green: 0x4A / 255, blue: 0x6E / 255),
                       ground: Color(red: 0x35 / 255, green: 0x50 / 255, blue: 0x2F / 255),
                       hasSun: true)
    case .jungle:
        return Palette(skyTop: Color(red: 0x9F / 255, green: 0xD9 / 255, blue: 0x8B / 255),
                       skyBottom: Color(red: 0xF5 / 255, green: 0xF0 / 255, blue: 0xA8 / 255),
                       hillFar: Color(red: 0x3F / 255, green: 0x8B / 255, blue: 0x45 / 255),
                       hillNear: Color(red: 0x23 / 255, green: 0x61 / 255, blue: 0x2C / 255),
                       ground: Color(red: 0x1B / 255, green: 0x4A / 255, blue: 0x22 / 255),
                       hasSun: true)
    case .village:
        return Palette(skyTop: Color(red: 0xF6 / 255, green: 0xCE / 255, blue: 0x7E / 255),
                       skyBottom: Color(red: 0xFD / 255, green: 0xEB / 255, blue: 0xB8 / 255),
                       hillFar: Color(red: 0xA9 / 255, green: 0x80 / 255, blue: 0x55 / 255),
                       hillNear: Color(red: 0x7C / 255, green: 0x5B / 255, blue: 0x37 / 255),
                       ground: Color(red: 0x8F / 255, green: 0xA7 / 255, blue: 0x5A / 255),
                       hasSun: true)
    case .sea:
        return Palette(skyTop: Color(red: 0x8F / 255, green: 0xC9 / 255, blue: 0xE8 / 255),
                       skyBottom: Color(red: 0xD9 / 255, green: 0xEE / 255, blue: 0xF9 / 255),
                       hillFar: Color(red: 0x2E / 255, green: 0x86 / 255, blue: 0xC1 / 255),
                       hillNear: Color(red: 0x1B / 255, green: 0x5E / 255, blue: 0x86 / 255),
                       ground: Color(red: 0x14 / 255, green: 0x40 / 255, blue: 0x5E / 255),
                       hasSun: true)
    case .plantation:
        return Palette(skyTop: Color(red: 0xF7 / 255, green: 0xD7 / 255, blue: 0x7E / 255),
                       skyBottom: Color(red: 0xFC / 255, green: 0xEF / 255, blue: 0xC0 / 255),
                       hillFar: Color(red: 0x8A / 255, green: 0xA4 / 255, blue: 0x4E / 255),
                       hillNear: Color(red: 0x5F / 255, green: 0x7A / 255, blue: 0x34 / 255),
                       ground: Color(red: 0x6B / 255, green: 0x6B / 255, blue: 0x33 / 255),
                       hasSun: true)
    case .townSquare:
        return Palette(skyTop: Color(red: 0xEF / 255, green: 0xD9 / 255, blue: 0xA8 / 255),
                       skyBottom: Color(red: 0xFB / 255, green: 0xF0 / 255, blue: 0xD6 / 255),
                       hillFar: Color(red: 0xB4 / 255, green: 0x9A / 255, blue: 0x6C / 255),
                       hillNear: Color(red: 0x8A / 255, green: 0x74 / 255, blue: 0x51 / 255),
                       ground: Color(red: 0xC2 / 255, green: 0xB4 / 255, blue: 0x8C / 255),
                       hasSun: true)
    case .church:
        return Palette(skyTop: Color(red: 0xBF / 255, green: 0xD8 / 255, blue: 0xF2 / 255),
                       skyBottom: Color(red: 0xEA / 255, green: 0xF2 / 255, blue: 0xFB / 255),
                       hillFar: Color(red: 0x9D / 255, green: 0xA9 / 255, blue: 0xBF / 255),
                       hillNear: Color(red: 0x6F / 255, green: 0x7B / 255, blue: 0x92 / 255),
                       ground: Color(red: 0x8B / 255, green: 0x9A / 255, blue: 0x63 / 255),
                       hasSun: true)
    case .courtroom:
        return Palette(skyTop: Color(red: 0xD9 / 255, green: 0xC9 / 255, blue: 0xE8 / 255),
                       skyBottom: Color(red: 0xF1 / 255, green: 0xE8 / 255, blue: 0xF7 / 255),
                       hillFar: Color(red: 0x8F / 255, green: 0x7B / 255, blue: 0xA8 / 255),
                       hillNear: Color(red: 0x6A / 255, green: 0x58 / 255, blue: 0x80 / 255),
                       ground: Color(red: 0x9E / 255, green: 0x8F / 255, blue: 0xAF / 255),
                       hasSun: false)
    case .harbour:
        return Palette(skyTop: Color(red: 0x7F / 255, green: 0xC4 / 255, blue: 0xE8 / 255),
                       skyBottom: Color(red: 0xDD / 255, green: 0xF1 / 255, blue: 0xFA / 255),
                       hillFar: Color(red: 0x3C / 255, green: 0x8F / 255, blue: 0xB8 / 255),
                       hillNear: Color(red: 0x27 / 255, green: 0x6B / 255, blue: 0x8C / 255),
                       ground: Color(red: 0x2C / 255, green: 0x6C / 255, blue: 0x8A / 255),
                       hasSun: true)
    case .podium:
        return Palette(skyTop: Color(red: 0xF5 / 255, green: 0xC8 / 255, blue: 0x6B / 255),
                       skyBottom: Color(red: 0xFD / 255, green: 0xE7 / 255, blue: 0xAE / 255),
                       hillFar: Color(red: 0xC9 / 255, green: 0xA2 / 255, blue: 0x4A / 255),
                       hillNear: Color(red: 0x9B / 255, green: 0x7C / 255, blue: 0x34 / 255),
                       ground: Color(red: 0xB8 / 255, green: 0xA2 / 255, blue: 0x4F / 255),
                       hasSun: true)
    case .parade:
        return Palette(skyTop: Color(red: 0x6E / 255, green: 0xC1 / 255, blue: 0xE4 / 255),
                       skyBottom: Color(red: 0xFF / 255, green: 0xF1 / 255, blue: 0xC2 / 255),
                       hillFar: Color(red: 0x3E / 255, green: 0x9B / 255, blue: 0x5F / 255),
                       hillNear: Color(red: 0x25 / 255, green: 0x70 / 255, blue: 0x3F / 255),
                       ground: Color(red: 0x2F / 255, green: 0x8A / 255, blue: 0x4E / 255),
                       hasSun: true)
    case .school:
        return Palette(skyTop: Color(red: 0xA8 / 255, green: 0xD8 / 255, blue: 0xF0 / 255),
                       skyBottom: Color(red: 0xE9 / 255, green: 0xF6 / 255, blue: 0xFD / 255),
                       hillFar: Color(red: 0x7F / 255, green: 0xA9 / 255, blue: 0x6B / 255),
                       hillNear: Color(red: 0x5C / 255, green: 0x85 / 255, blue: 0x50 / 255),
                       ground: Color(red: 0x97 / 255, green: 0xB9 / 255, blue: 0x6F / 255),
                       hasSun: true)
    }
}

/// Renders one illustrated story page: sky gradient, sun, clouds, layered hills
/// and a large friendly symbol that anchors the page for pre-readers.
public struct HeroArtworkView: View {
    public let scene: HeroScene
    public var showSymbol: Bool = true
    public var description: String?
    public var symbolFontSize: CGFloat = 104

    public init(scene: HeroScene, showSymbol: Bool = true, description: String? = nil, symbolFontSize: CGFloat = 104) {
        self.scene = scene
        self.showSymbol = showSymbol
        self.description = description
        self.symbolFontSize = symbolFontSize
    }

    public var body: some View {
        let palette = paletteFor(scene.backdrop)
        ZStack(alignment: .center) {
            Canvas { context, size in
                // Sky gradient
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .linearGradient(
                        Gradient(colors: [palette.skyTop, palette.skyBottom]),
                        startPoint: CGPoint(x: 0, y: 0),
                        endPoint: CGPoint(x: 0, y: size.height)
                    )
                )
                if palette.hasSun {
                    drawSun(in: &context, size: size)
                    drawClouds(in: &context, size: size)
                }
                drawHills(palette: palette, in: &context, size: size)
            }
            .accessibilityHidden(true)

            if showSymbol {
                Text(scene.symbol)
                    .font(.system(size: symbolFontSize))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.themeOnBackground)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel(description ?? scene.symbol)
    }

    private func drawSun(in context: inout GraphicsContext, size: CGSize) {
        let radius = min(size.width, size.height) * 0.10
        let center = CGPoint(x: size.width * 0.78, y: size.height * 0.20)
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - radius * 2.1, y: center.y - radius * 2.1,
                                   width: radius * 4.2, height: radius * 4.2)),
            with: .color(Color.heroGold.opacity(0.28))
        )
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                                   width: radius * 2, height: radius * 2)),
            with: .color(Color.heroGold)
        )
    }

    private func drawClouds(in context: inout GraphicsContext, size: CGSize) {
        let puffs: [(CGFloat, CGFloat, CGFloat)] = [
            (0.18, 0.14, 0.075),
            (0.38, 0.09, 0.055),
            (0.62, 0.17, 0.065)
        ]
        for (fx, fy, fr) in puffs {
            let cx = size.width * fx
            let cy = size.height * fy
            let r = min(size.width, size.height) * fr
            context.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)),
                         with: .color(.white.opacity(0.55)))
            context.fill(Path(ellipseIn: CGRect(x: cx + r * 0.9 - r * 0.8, y: cy + r * 0.15 - r * 0.8,
                                                width: r * 1.6, height: r * 1.6)),
                         with: .color(.white.opacity(0.45)))
            context.fill(Path(ellipseIn: CGRect(x: cx - r * 0.85 - r * 0.7, y: cy - r * 0.7,
                                                width: r * 1.4, height: r * 1.4)),
                         with: .color(.white.opacity(0.40)))
        }
    }

    private func drawHills(palette: Palette, in context: inout GraphicsContext, size: CGSize) {
        // Far hills: gentle rolling silhouette (24 steps).
        var far = Path()
        far.move(to: CGPoint(x: 0, y: size.height * 0.62))
        let farSteps = 24
        for i in 0...farSteps {
            let x = size.width * CGFloat(i) / CGFloat(farSteps)
            let y = size.height * (0.60 + 0.06 * sin(Double(i) * 0.9))
            far.addLine(to: CGPoint(x: x, y: y))
        }
        far.addLine(to: CGPoint(x: size.width, y: size.height))
        far.addLine(to: CGPoint(x: 0, y: size.height))
        far.closeSubpath()
        context.fill(far, with: .color(palette.hillFar.opacity(0.75)))

        // Near hills: steeper, nearer (16 steps).
        var near = Path()
        near.move(to: CGPoint(x: 0, y: size.height * 0.74))
        let nearSteps = 16
        for i in 0...nearSteps {
            let x = size.width * CGFloat(i) / CGFloat(nearSteps)
            let y = size.height * (0.73 + 0.07 * sin(Double(i) * 1.4 + 2.0))
            near.addLine(to: CGPoint(x: x, y: y))
        }
        near.addLine(to: CGPoint(x: size.width, y: size.height))
        near.addLine(to: CGPoint(x: 0, y: size.height))
        near.closeSubpath()
        context.fill(near, with: .color(palette.hillNear.opacity(0.85)))

        // Ground strip.
        context.fill(
            Path(CGRect(x: 0, y: size.height * 0.86, width: size.width, height: size.height * 0.14)),
            with: .color(palette.ground.opacity(0.55))
        )
    }
}

/// Compact circular "thumb" of a scene, used on hero cards.
public struct SceneThumbView: View {
    public let scene: HeroScene
    public var symbolSize: CGFloat = 56

    public init(scene: HeroScene, symbolSize: CGFloat = 56) {
        self.scene = scene
        self.symbolSize = symbolSize
    }

    public var body: some View {
        ZStack {
            HeroArtworkView(scene: scene, showSymbol: false)
            Text(scene.symbol)
                .font(.system(size: symbolSize))
                .multilineTextAlignment(.center)
                .accessibilityHidden(true)
        }
        .accessibilityLabel(scene.symbol)
    }
}

/// Decorative Jamaican flag ribbon used as a divider on the home screen.
public struct JamaicaRibbonView: View {
    public init() {}

    public var body: some View {
        HStack(spacing: 0) {
            Rectangle().fill(Color.heroGreen)
            Rectangle().fill(Color.heroBlack)
            Rectangle().fill(Color.heroGold)
        }
        .frame(width: 120, height: 12)
        .accessibilityHidden(true)
    }
}
