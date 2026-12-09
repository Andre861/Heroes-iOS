import HeroesCore
import SwiftUI

/// Sizes the portrait before laying out text. On wide, short windows the text
/// moves beside it. 1:1 port of PortraitSpread.kt.
public struct PortraitSpreadView<Detail: View>: View {
    public let hero: Hero
    public let detailReserve: CGFloat
    public var onPortraitTap: (() -> Void)?
    @ViewBuilder public let detail: () -> Detail

    public init(
        hero: Hero,
        detailReserve: CGFloat,
        onPortraitTap: (() -> Void)? = nil,
        @ViewBuilder detail: @escaping () -> Detail
    ) {
        self.hero = hero
        self.detailReserve = detailReserve
        self.onPortraitTap = onPortraitTap
        self.detail = detail
    }

    public var body: some View {
        GeometryReader { geo in
            let maxWidth = geo.size.width
            let maxHeight = geo.size.height
            let split = maxWidth >= 540 && maxWidth > maxHeight * 1.35
            if split {
                let portraitWidth = min(maxWidth * 0.47, max(maxHeight - 34, 136), 540)
                HStack(alignment: .center, spacing: 20) {
                    ScrollView(.vertical) {
                        portraitView
                            .frame(width: portraitWidth)
                            .frame(maxHeight: .infinity, alignment: .center)
                    }
                    ScrollView(.vertical) {
                        detail()
                            .frame(maxWidth: .infinity)
                            .frame(maxHeight: .infinity, alignment: .center)
                    }
                }
                .padding(.vertical, 4)
            } else {
                let portraitWidth = min(maxWidth, max(maxHeight - detailReserve - 32, 200), 540)
                ScrollView(.vertical) {
                    VStack(spacing: 12) {
                        portraitView
                            .frame(width: portraitWidth)
                        detail()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
        }
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private var portraitView: some View {
        if let onPortraitTap {
            Button(action: onPortraitTap) {
                HeroPortraitView(hero: hero)
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(hero.title)
            .accessibilityHint("Open story")
            .accessibilityAddTraits(.isButton)
        } else {
            HeroPortraitView(hero: hero)
        }
    }
}
