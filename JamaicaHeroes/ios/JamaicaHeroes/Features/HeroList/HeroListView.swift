import HeroesCore
import SwiftUI

/// Home / hero carousel — 1:1 port of Android HeroListScreen.
public struct HeroListView: View {
    @Environment(HeroRepository.self) private var repository
    @Environment(AppRouter.self) private var router

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                JamaicaRibbonView()
                progressCard
                heroCards
            }
            .padding(20)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(Color.themeBackground)
        .navigationTitle("Heroes of Jamaica")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button { router.openRewards() } label: {
                        Image(systemName: "trophy.fill")
                    }
                    .accessibilityLabel("My badges")
                    Button { router.openSettings() } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityLabel("Settings")
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("🇯🇲").font(.system(size: 56)).accessibilityHidden(true)
            Text("Meet Jamaica's Heroes!")
                .font(.heroHeadlineLarge)
                .foregroundStyle(Color.themeOnBackground)
                .multilineTextAlignment(.center)
            Text("Tap a hero to hear their story and earn a badge.")
                .font(.heroBodyLarge)
                .foregroundStyle(Color.themeOnSurfaceVariant)
                .multilineTextAlignment(.center)
        }
    }

    private var progressCard: some View {
        HStack(spacing: 20) {
            ProgressRingView(
                percent: repository.progress.percent,
                completed: repository.progress.completedCount,
                total: repository.progress.totalCount
            )
            .background(Circle().fill(Color.heroGreen))
            VStack(alignment: .leading, spacing: 8) {
                Text(repository.progress.allComplete ? "You did it! 🎉" : "Collect all 7 badges!")
                    .font(.heroTitleLarge)
                    .foregroundStyle(Color.themeOnSurface)
                Text(repository.progress.allComplete
                     ? "You finished every story. The parade is ready!"
                     : "Finish a story to earn its badge.")
                    .font(.heroBodyMedium)
                    .foregroundStyle(Color.themeOnSurfaceVariant)
                if !repository.progress.allComplete {
                    BigKidButton(text: "My badges", emoji: "🏆") { router.openRewards() }
                } else {
                    BigKidButton(text: "Join the parade!", emoji: "🎺") { router.openRewards() }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .background(Color.themeSurface)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.themeOutlineVariant, lineWidth: 1))
    }

    private var heroCards: some View {
        VStack(spacing: 16) {
            ForEach(repository.heroes) { hero in
                heroCard(hero)
            }
        }
    }

    private func heroCard(_ hero: Hero) -> some View {
        let earned = repository.progress.isCompleted(hero.id)
        return Button { router.openHero(hero.id) } label: {
            HStack(spacing: 16) {
                SceneThumbView(scene: hero.scenes[0], symbolSize: 44)
                    .frame(width: 76, height: 76)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 6) {
                    Text(hero.displayName)
                        .font(.heroTitleMedium)
                        .foregroundStyle(Color.themeOnSurface)
                        .lineLimit(1)
                    Text(hero.title)
                        .font(.heroBodyMedium)
                        .foregroundStyle(Color.themeOnSurfaceVariant)
                        .lineLimit(2)
                    BadgeChipView(symbol: hero.badgeSymbol, name: hero.badgeName, earned: earned)
                }
                Spacer(minLength: 0)
                VStack(spacing: 8) {
                    if earned {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.heroGreen)
                    }
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color.themeOnSurfaceVariant)
                }
            }
            .padding(16)
            .background(Color.themeSurface)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(earned ? Color.heroGold : Color.themeOutlineVariant, lineWidth: earned ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(hero.displayName). \(hero.title). \(earned ? "Badge earned: \(hero.badgeName)" : "Tap to hear the story")")
    }
}
