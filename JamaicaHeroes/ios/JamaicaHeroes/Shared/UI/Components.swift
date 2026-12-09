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
            Image(icon)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)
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
                               startAngle: start.radians, endAngle: end.radians, clockwise: false)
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
