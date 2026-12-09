import HeroesCore
import SwiftUI

/// A full, uncropped JIS portrait with its credit outside the image.
/// 1:1 port of HeroPortrait.kt. All seven original JIS files are 700 × 711 px.
public struct HeroPortraitView: View {
    public let hero: Hero
    public var modifierWidth: CGFloat?

    public init(hero: Hero) {
        self.hero = hero
    }

    private struct PortraitInfo {
        let imageName: String
        let isHistoricalLikeness: Bool
    }

    private var portrait: PortraitInfo? {
        switch hero.id {
        case "nanny": return PortraitInfo(imageName: "portrait_nanny", isHistoricalLikeness: true)
        case "sharpe": return PortraitInfo(imageName: "portrait_sharpe", isHistoricalLikeness: true)
        case "garvey": return PortraitInfo(imageName: "portrait_garvey", isHistoricalLikeness: false)
        case "gordon": return PortraitInfo(imageName: "portrait_gordon", isHistoricalLikeness: false)
        case "bogle": return PortraitInfo(imageName: "portrait_bogle", isHistoricalLikeness: true)
        case "manley": return PortraitInfo(imageName: "portrait_manley", isHistoricalLikeness: false)
        case "bustamante": return PortraitInfo(imageName: "portrait_bustamante", isHistoricalLikeness: false)
        default: return nil
        }
    }

    public var body: some View {
        Group {
            if let portrait {
                VStack(spacing: 0) {
                    Image(portrait.imageName)
                        .resizable()
                        .aspectRatio(700.0 / 711.0, contentMode: .fit)
                        .accessibilityLabel(accessibilityDescription(for: portrait))
                    Text(credit(for: portrait))
                        .font(.heroLabelMedium)
                        .foregroundStyle(Color.themeOnSurfaceVariant)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .accessibilityHidden(true)
                }
                .padding(.top, 6)
                .padding(.horizontal, 6)
                .background(Color.themeSurface)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.themeOutlineVariant, lineWidth: 1)
                )
            } else {
                HeroArtworkView(scene: hero.scenes[0], description: hero.title)
                    .aspectRatio(700.0 / 711.0, contentMode: .fit)
            }
        }
    }

    private func accessibilityDescription(for portrait: PortraitInfo) -> String {
        if portrait.isHistoricalLikeness {
            return "Historical likeness of \(hero.title), from the Jamaica Information Service"
        }
        return "Portrait of \(hero.title), from the Jamaica Information Service"
    }

    private func credit(for portrait: PortraitInfo) -> String {
        portrait.isHistoricalLikeness
            ? "Historical likeness · Jamaica Information Service"
            : "Source: Jamaica Information Service"
    }
}
