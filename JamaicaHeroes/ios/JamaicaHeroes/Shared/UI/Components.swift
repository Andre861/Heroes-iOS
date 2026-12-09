import SwiftUI

// Kid-friendly controls — 1:1 port of Components.kt. Big touch targets for small fingers.

/// Big, chunky, kid-friendly primary button. Minimum 64pt tall.
public struct BigKidButton: View {
    public let text: String
    public var emoji: String?
    public var container: Color = .heroGreen
    public var contentColor: Color = .white
    public var enabled: Bool = true
    public var action: () -> Void

    public init(
        text: String,
        emoji: String? = nil,
        container: Color = .heroGreen,
        contentColor: Color = .white,
        enabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.text = text
        self.emoji = emoji
        self.container = container
        self.contentColor = contentColor
        self.enabled = enabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let emoji {
                    Text(emoji).font(.system(size: 24))
                }
                Text(text)
                    .font(.heroLabelLarge.weight(.heavy))
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
        .background(container)
        .foregroundStyle(contentColor)
        .clipShape(Capsule())
        .opacity(enabled ? 1 : 0.38)
        .disabled(!enabled)
    }
}

/// Secondary outlined button, same generous touch target.
public struct KidOutlinedButton: View {
    public let text: String
    public var emoji: String?
    public var action: () -> Void

    public init(text: String, emoji: String? = nil, action: @escaping () -> Void) {
        self.text = text
        self.emoji = emoji
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let emoji {
                    Text(emoji).font(.system(size: 22))
                }
                Text(text).font(.heroLabelLarge)
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.themePrimary)
        .overlay(Capsule().stroke(Color.themeOutline, lineWidth: 1))
    }
}

/// Circular tonal icon button (52pt) — replaces Material FilledTonalIconButton.
public struct TonalIconButton: View {
    public let icon: String
    public let label: String
    public var enabled: Bool = true
    public var action: () -> Void

    public init(icon: String, label: String, enabled: Bool = true, action: @escaping () -> Void) {
        self.icon = icon
        self.label = label
        self.enabled = enabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            KidIcon(icon, size: 24)
                .frame(width: 52, height: 52)
        }
        .buttonStyle(.plain)
        .background(Color.themeSecondaryContainer)
        .foregroundStyle(Color.themeOnSecondaryContainer)
        .clipShape(Circle())
        .opacity(enabled ? 1 : 0.38)
        .disabled(!enabled)
        .accessibilityLabel(label)
    }
}

/// Circular progress ring showing how many hero badges the child has earned.
public struct ProgressRingView: View {
    public let percent: Int
    public let completed: Int
    public let total: Int
    public var ringColor: Color = .heroGold

    public init(percent: Int, completed: Int, total: Int, ringColor: Color = .heroGold) {
        self.percent = percent
        self.completed = completed
        self.total = total
        self.ringColor = ringColor
    }

    public var body: some View {
        let safePercent = min(max(percent, 0), 100)
        ZStack {
            Canvas { context, size in
                let stroke = min(size.width, size.height) * 0.11
                let rect = CGRect(
                    x: stroke / 2, y: stroke / 2,
                    width: size.width - stroke, height: size.height - stroke
                )
                let track = Path(ellipseIn: rect)
                context.stroke(track, with: .color(.white.opacity(0.30)),
                               lineWidth: stroke)
                if safePercent > 0 {
                    var arc = Path()
                    let start = Angle(degrees: -90)
                    let end = start + Angle(degrees: 360 * Double(safePercent) / 100.0)
                    arc.addArc(center: CGPoint(x: size.width / 2, y: size.height / 2),
                               radius: (min(size.width, size.height) - stroke) / 2,
                               startAngle: start, endAngle: end, clockwise: false)
                    context.stroke(arc, with: .color(ringColor), lineWidth: stroke)
                }
            }
            VStack {
                Text("\(completed)/\(total)")
                    .font(.heroHeadlineMedium.weight(.black))
                    .foregroundStyle(.white)
                Text("badges")
                    .font(.heroBodyMedium)
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .frame(width: 120, height: 120)
        .accessibilityLabel("\(completed) of \(total) heroes completed, \(safePercent) percent")
    }
}

/// Small pill showing a hero's earned badge.
public struct BadgeChipView: View {
    public let symbol: String
    public let name: String
    public let earned: Bool

    public init(symbol: String, name: String, earned: Bool) {
        self.symbol = symbol
        self.name = name
        self.earned = earned
    }

    public var body: some View {
        HStack(spacing: 8) {
            Text(earned ? symbol : "❓").font(.system(size: 22))
            Text(earned ? name : "Locked")
                .font(earned ? .heroBodyMedium.weight(.bold) : .heroBodyMedium)
                .foregroundStyle(earned ? Color.themeOnSurface : Color.themeOnSurfaceVariant)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background {
            if earned {
                Capsule().fill(Color.heroGold.opacity(0.28))
            } else {
                Capsule().fill(Color.themeSurfaceVariant)
            }
        }
    }
}

/// Large centered emoji used as illustration in empty/celebration states.
public struct BigEmojiView: View {
    public let symbol: String
    public var size: CGFloat = 96

    public init(_ symbol: String, size: CGFloat = 96) {
        self.symbol = symbol
        self.size = size
    }

    public var body: some View {
        Text(symbol)
            .font(.system(size: size))
            .multilineTextAlignment(.center)
            .accessibilityHidden(true)
    }
}

/// Kid icon drawn natively from the Android vector paths (24x24 viewport,
/// 1.9 stroke, round caps/joins) — no asset-catalog dependency, so these
/// always render. Replaces Image("ic_kid_*") which shipped empty.
public struct KidIcon: View {
    public let name: String
    public var size: CGFloat = 24

    public init(_ name: String, size: CGFloat = 24) {
        self.name = name
        self.size = size
    }

    public var body: some View {
        Path { p in build(&p) }
            .stroke(style: StrokeStyle(lineWidth: max(1.5, 1.9 * size / 24), lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }

    private func build(_ p: inout Path) {
        func s(_ v: CGFloat) -> CGFloat { v * size / 24 }
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: s(x), y: s(y)) }
        func move(_ x: CGFloat, _ y: CGFloat) { p.move(to: pt(x, y)) }
        func line(_ x: CGFloat, _ y: CGFloat) { p.addLine(to: pt(x, y)) }
        switch name {
        case "ic_kid_back":
            move(20, 12); line(4, 12)
            move(10, 6); line(4, 12); line(10, 18)
        case "ic_kid_next":
            move(4, 12); line(20, 12)
            move(14, 6); line(20, 12); line(14, 18)
        case "ic_kid_star":
            move(12, 3); line(14.8, 8.7); line(21, 9.6); line(16.5, 14); line(17.6, 20.2); line(12, 17.3); line(6.4, 20.2); line(7.5, 14); line(3, 9.6); line(9.2, 8.7); line(12, 3)
        case "ic_kid_settings":
            p.addEllipse(in: CGRect(x: s(8.5), y: s(8.5), width: s(7), height: s(7)))
            move(10, 3); line(14, 3); line(14.6, 5.6); line(16.1, 6.5); line(18.7, 5.8); line(20.7, 9.2); line(18.8, 11); line(18.8, 13); line(20.7, 14.8); line(18.7, 18.2); line(16.1, 17.5); line(14.6, 18.4); line(14, 21); line(10, 21); line(9.4, 18.4); line(7.9, 17.5); line(5.3, 18.2); line(3.3, 14.8); line(5.2, 13); line(5.2, 11); line(3.3, 9.2); line(5.3, 5.8); line(7.9, 6.5); line(9.4, 5.6); line(10, 3)
        case "ic_kid_listen":
            move(11, 5); line(6, 9); line(3, 9); line(3, 15); line(6, 15); line(11, 19); line(11, 5)
            move(15, 9); p.addCurve(to: pt(15, 15), control1: pt(17, 10.5), control2: pt(17, 13.5))
            move(18, 6); p.addCurve(to: pt(18, 18), control1: pt(22, 9), control2: pt(22, 15))
        case "ic_kid_mute":
            move(11, 5); line(6, 9); line(3, 9); line(3, 15); line(6, 15); line(11, 19); line(11, 5)
            move(15, 9); line(21, 15)
            move(21, 9); line(15, 15)
        case "ic_kid_replay":
            move(11, 3); line(7, 7); line(11, 11)
            move(7, 7); line(13, 7)
            p.addArc(center: pt(13, 14), radius: s(7), startAngle: Angle(degrees: -90), endAngle: Angle(degrees: 180), clockwise: true)
        case "ic_kid_captions":
            p.addRoundedRect(in: CGRect(x: s(3), y: s(5), width: s(18), height: s(14)), cornerSize: CGSize(width: s(1), height: s(1)))
            move(10, 10); line(7, 10); line(7, 14); line(10, 14)
            move(17, 10); line(14, 10); line(14, 14); line(17, 14)
        case "ic_kid_captions_off":
            move(8, 5); line(20, 5); p.addQuadCurve(to: pt(21, 6), control: pt(21, 5))
            line(21, 17)
            move(16, 19); line(4, 19); p.addQuadCurve(to: pt(3, 18), control: pt(3, 19))
            line(3, 8)
            move(17, 10); line(14, 10); line(14, 12)
            move(10, 14); line(7, 14); line(7, 11)
            move(3, 3); line(21, 21)
        default:
            move(4, 5); line(20, 5); line(20, 19); line(4, 19); line(4, 5)
        }
    }
}

/// Section heading with a friendly emoji.
public struct SectionHeaderView: View {
    public let emoji: String
    public let title: String

    public init(emoji: String, title: String) {
        self.emoji = emoji
        self.title = title
    }

    public var body: some View {
        HStack(spacing: 10) {
            Text(emoji).font(.system(size: 26))
            Text(title)
                .font(.heroTitleLarge)
                .foregroundStyle(Color.themeOnBackground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityAddTraits(.isHeader)
    }
}
