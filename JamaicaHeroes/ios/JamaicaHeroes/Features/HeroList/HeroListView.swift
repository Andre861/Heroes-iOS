import HeroesCore
import SwiftUI

/// Home / hero carousel — 1:1 port of Android HeroListScreen:
/// a swipeable pager of full JIS portraits (PortraitSpread) with the hero
/// name below, a "Listen to the story" button, prev/next buttons and dots.
public struct HeroListView: View {
    @Environment(HeroRepository.self) private var repository
    @Environment(AppRouter.self) private var router
    @State private var page: Int = 0

    public init() {}

    public var body: some View {
        let heroes = repository.heroes
        let safePage = min(max(page, 0), max(heroes.count - 1, 0))
        let currentHero = heroes.indices.contains(safePage) ? heroes[safePage] : nil
        let completed = currentHero.map { repository.progress.isCompleted($0.id) } ?? false

        VStack(spacing: 0) {
            headerBar

            TabView(selection: Binding(
                get: { safePage },
                set: { page = $0 }
            )) {
                ForEach(Array(heroes.enumerated()), id: \.element.id) { index, hero in
                    PortraitSpreadView(
                        hero: hero,
                        detailReserve: 94,
                        onPortraitTap: { router.openHero(hero.id) }
                    ) {
                        heroName(hero)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(minHeight: 0, maxHeight: .infinity)

            if let currentHero {
                VStack(spacing: 6) {
                    BigKidButton(
                        text: completed ? "Listen again" : "Listen to the story",
                        emoji: "🎧"
                    ) { router.openHero(currentHero.id) }
                        .frame(maxWidth: 540)

                    HStack(spacing: 12) {
                        TonalIconButton(icon: "ic_kid_back", label: "Previous hero", enabled: safePage > 0) {
                            withAnimation { page = safePage - 1 }
                        }
                        VStack(spacing: 4) {
                            HStack(spacing: 6) {
                                ForEach(heroes.indices, id: \.self) { index in
                                    Circle()
                                        .fill(index == safePage ? Color.themePrimary : Color.themeOutline)
                                        .frame(width: index == safePage ? 11 : 7, height: index == safePage ? 11 : 7)
                                        .accessibilityHidden(true)
                                }
                            }
                            Text("Hero \(safePage + 1) of \(heroes.count)")
                                .font(.heroLabelLarge)
                                .foregroundStyle(Color.themeOnSurfaceVariant)
                        }
                        .frame(maxWidth: .infinity)
                        TonalIconButton(icon: "ic_kid_next", label: "Next hero", enabled: safePage < heroes.count - 1) {
                            withAnimation { page = safePage + 1 }
                        }
                    }
                    .frame(maxWidth: 540)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity)
            }
        }
        .background(Color.themeBackground)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerBar: some View {
        let heroes = repository.heroes
        return HStack(spacing: 8) {
            Text("Heroes of Jamaica")
                .font(.heroTitleLarge.weight(.black))
                .foregroundStyle(Color.themePrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            Button { router.openRewards() } label: {
                KidIcon("ic_kid_star", size: 26)
                    .frame(width: 48, height: 48)
                    .background(Color.themeSecondaryContainer)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.themePrimary)
            .accessibilityLabel("My badges")
            .accessibilityValue("\(repository.progress.completedCount) of \(heroes.count) badges earned")
            Button { router.openSettings() } label: {
                KidIcon("ic_kid_settings", size: 26)
                    .frame(width: 48, height: 48)
                    .background(Color.themeSecondaryContainer)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.themeOnSurface)
            .accessibilityLabel("Grown-ups: settings")
        }
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .padding(.top, 4)
    }

    private func heroName(_ hero: Hero) -> some View {
        VStack(spacing: 2) {
            Text(hero.heroine ? "National Heroine" : "National Hero")
                .font(.heroLabelLarge)
                .foregroundStyle(Color.themePrimary)
            Text(hero.title)
                .font(.heroHeadlineMedium.weight(.black))
                .foregroundStyle(Color.themeOnBackground)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity)
    }
}
