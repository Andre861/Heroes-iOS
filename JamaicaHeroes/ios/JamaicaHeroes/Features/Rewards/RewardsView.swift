import HeroesCore
import SwiftUI

/// Badge gallery — 1:1 port of Android RewardsScreen.
public struct RewardsView: View {
    @Environment(HeroRepository.self) private var repository
    @Environment(AppRouter.self) private var router
    @State private var showParade = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                if repository.progress.allComplete {
                    paradeCard
                }
                badgeGrid
            }
            .padding(20)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
        .background(Color.themeBackground)
        .navigationTitle("My badges")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showParade) {
            ParadeView()
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.heroGreen).frame(width: 150, height: 150)
                ProgressRingView(
                    percent: repository.progress.percent,
                    completed: repository.progress.completedCount,
                    total: repository.progress.totalCount
                )
            }
            Text("\(repository.progress.completedCount) of \(repository.progress.totalCount) badges")
                .font(.heroTitleLarge)
                .foregroundStyle(Color.themeOnBackground)
            Text(repository.progress.allComplete
                 ? "Amazing! You collected every badge! 🎉"
                 : "Listen to a hero's story to earn their badge.")
                .font(.heroBodyLarge)
                .foregroundStyle(Color.themeOnSurfaceVariant)
                .multilineTextAlignment(.center)
            JamaicaRibbonView()
        }
    }

    private var paradeCard: some View {
        VStack(spacing: 12) {
            Text("🎺 National Heroes Day Parade 🎺").font(.heroTitleLarge).foregroundStyle(Color.themeOnSurface)
            Text("You finished all seven stories — join the celebration!")
                .font(.heroBodyMedium).foregroundStyle(Color.themeOnSurfaceVariant).multilineTextAlignment(.center)
            BigKidButton(text: "Join the parade!", emoji: "🇯🇲") { showParade = true }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.themeSurface)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.heroGold, lineWidth: 2))
    }

    private var badgeGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
            ForEach(repository.heroes) { hero in
                badgeCard(hero)
            }
        }
    }

    private func badgeCard(_ hero: Hero) -> some View {
        let earned = repository.progress.isCompleted(hero.id)
        return Button {
            if earned { router.openHeroFromRewards(hero.id) }
        } label: {
            VStack(spacing: 12) {
                HeroPortraitView(hero: hero)
                    .frame(height: 170)
                    .clipped()
                Text(earned ? hero.badgeSymbol : "❓").font(.system(size: 64))
                Text(hero.displayName).font(.heroTitleMedium).foregroundStyle(Color.themeOnSurface)
                BadgeChipView(symbol: hero.badgeSymbol, name: hero.badgeName, earned: earned)
                Text(hero.keyMessage)
                    .font(.heroBodyMedium)
                    .foregroundStyle(Color.themeOnSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                if earned {
                    Text("Tap to hear again 🔊").font(.heroLabelMedium).foregroundStyle(Color.themePrimary)
                } else {
                    Text("Listen to the story to earn this badge").font(.heroLabelMedium).foregroundStyle(Color.themeOnSurfaceVariant)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color.themeSurface)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(earned ? Color.heroGold : Color.themeOutlineVariant, lineWidth: earned ? 2 : 1))
            .opacity(earned ? 1 : 0.72)
        }
        .buttonStyle(.plain)
        .disabled(!earned)
        .accessibilityLabel(earned ? "\(hero.displayName), badge earned: \(hero.badgeName)" : "\(hero.displayName), badge locked")
    }
}

/// Unlockable finale at 7/7 — National Heroes Day Parade. 1:1 port of ParadeView.
public struct ParadeView: View {
    @Environment(HeroRepository.self) private var repository
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            ConfettiOverlayView(seed: ConfettiOverlayView.seed(for: "parade"))
            ScrollView {
                VStack(spacing: 20) {
                    Text("🇯🇲").font(.system(size: 72)).accessibilityHidden(true)
                    Text("National Heroes Day Parade!").font(.heroHeadlineLarge)
                        .foregroundStyle(Color.themeOnBackground).multilineTextAlignment(.center)
                    Text("You listened to every hero's story and earned all 7 badges. Great job!")
                        .font(.heroBodyLarge).foregroundStyle(Color.themeOnSurfaceVariant).multilineTextAlignment(.center)
                    JamaicaRibbonView()
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(repository.heroes) { hero in
                                VStack(spacing: 8) {
                                    HeroPortraitView(hero: hero).frame(width: 200)
                                    Text(hero.badgeSymbol).font(.system(size: 40))
                                    Text(hero.displayName).font(.heroTitleMedium).foregroundStyle(Color.themeOnBackground)
                                }
                                .padding(12)
                                .background(Color.themeSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                    BigKidButton(text: "🎉 Hurray!", emoji: nil) { dismiss() }
                        .frame(maxWidth: 420)
                    Text("Out of many, one people. 🇯🇲")
                        .font(.heroBodyLarge.weight(.bold)).foregroundStyle(Color.themeOnBackground)
                }
                .padding(24)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
        }
    }
}
