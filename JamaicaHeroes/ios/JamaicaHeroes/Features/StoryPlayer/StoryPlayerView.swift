import HeroesCore
import SwiftUI

/// Story reader state — 1:1 port of Android StoryPlayerViewModel paging + TTS auto-advance.
@MainActor
@Observable
public final class StoryPlayerViewModel {
    public let hero: Hero
    public var pageIndex: Int = 0
    public var isPlaying: Bool = false
    public var showBadge: Bool = false

    private let narrator: AVSpeechSynthesizerNarrator
    private let repository: HeroRepository

    public init(hero: Hero, repository: HeroRepository, narrator: AVSpeechSynthesizerNarrator) {
        self.hero = hero
        self.repository = repository
        self.narrator = narrator
        self.narrator.onFinished = { [weak self] in
            self?.handleNarrationFinished()
        }
    }

    public var scene: HeroScene { hero.scenes[min(pageIndex, hero.scenes.count - 1)] }
    public var isFirstPage: Bool { pageIndex == 0 }
    public var isLastPage: Bool { pageIndex >= hero.scenes.count - 1 }

    public func start() {
        repository.markSeen(hero.id)
        if repository.narrationEnabled { playCurrentPage() }
    }

    public func playCurrentPage() {
        guard repository.narrationEnabled else { return }
        let language: StorySpeech = repository.language == .patois ? .patois : .english
        isPlaying = true
        narrator.speak(text: hero.caption(for: scene, language: repository.language), language: language)
    }

    public func stop() {
        narrator.stop()
        isPlaying = false
    }

    public func goNext() {
        stop()
        if isLastPage { finishStory() } else { pageIndex += 1; pageIndexChanged() }
    }

    public func goPrevious() {
        guard !isFirstPage else { return }
        stop()
        pageIndex -= 1
        pageIndexChanged()
    }

    public func goToPage(_ index: Int) {
        pageIndex = min(max(index, 0), hero.scenes.count - 1)
        pageIndexChanged()
    }

    public func listenAgain() {
        showBadge = false
        pageIndex = 0
        playCurrentPage()
    }

    public func dismissBadge() { showBadge = false }

    private func pageIndexChanged() {
        if repository.narrationEnabled { playCurrentPage() }
    }

    private func handleNarrationFinished() {
        isPlaying = false
        if isLastPage { finishStory() } else { pageIndex += 1; pageIndexChanged() }
    }

    private func finishStory() {
        let wasCompleted = repository.progress.isCompleted(hero.id)
        repository.markCompleted(hero.id)
        isPlaying = false
        // Celebrate every completion on the last page (Android parity): badge overlay.
        _ = wasCompleted
        showBadge = true
    }

    public func shutdown() { narrator.shutdown() }
}

/// Four-page bilingual story reader with on-device narration and read-along captions.
public struct StoryPlayerView: View {
    public let heroId: String
    @Environment(HeroRepository.self) private var repository
    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router
    @State private var viewModel: StoryPlayerViewModel?

    public init(heroId: String) { self.heroId = heroId }

    public var body: some View {
        Group {
            if let viewModel, let hero = repository.hero(byId: heroId) {
                content(hero: hero, vm: viewModel)
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color.themeBackground)
        .navigationTitle(repository.hero(byId: heroId)?.displayName ?? "Story")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard viewModel == nil, let hero = repository.hero(byId: heroId) else { return }
            let vm = StoryPlayerViewModel(hero: hero, repository: repository, narrator: container.makeNarrator())
            viewModel = vm
            vm.start()
        }
        .onDisappear {
            viewModel?.stop()
        }
    }

    @ViewBuilder
    private func content(hero: Hero, vm: StoryPlayerViewModel) -> some View {
        ZStack {
            VStack(spacing: 16) {
                pager(hero: hero, vm: vm)
                controls(hero: hero, vm: vm)
            }
            .padding(16)

            if vm.showBadge {
                BadgeEarnedOverlay(hero: hero, vm: vm) { router.openRewardsReplacingStory() }
            }
        }
    }

    private func pager(hero: Hero, vm: StoryPlayerViewModel) -> some View {
        TabView(selection: Binding(
            get: { vm.pageIndex },
            set: { vm.goToPage($0) }
        )) {
            ForEach(Array(hero.scenes.enumerated()), id: \.offset) { index, scene in
                VStack(spacing: 16) {
                    HeroArtworkView(scene: scene, description: hero.caption(for: scene, language: repository.language))
                        .frame(maxWidth: .infinity)
                        .aspectRatio(4.0 / 3.0, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    if repository.captionsEnabled {
                        Text(hero.caption(for: scene, language: repository.language))
                            .font(.heroBodyLarge.weight(.semibold))
                            .foregroundStyle(Color.themeOnSurface)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                    Text("Page \(scene.page) of \(hero.scenes.count)")
                        .font(.heroLabelMedium)
                        .foregroundStyle(Color.themeOnSurfaceVariant)
                }
                .padding(20)
                .background(Color.themeSurface)
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .frame(maxWidth: 900)
        .frame(maxWidth: .infinity)
    }

    private func controls(hero: Hero, vm: StoryPlayerViewModel) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                roundButton(systemName: "backward.fill", label: "Back", enabled: !vm.isFirstPage) { vm.goPrevious() }
                roundButton(systemName: vm.isPlaying ? "stop.fill" : "play.fill",
                            label: vm.isPlaying ? "Stop reading" : "Read to me",
                            enabled: repository.narrationEnabled) {
                    vm.isPlaying ? vm.stop() : vm.playCurrentPage()
                }
                roundButton(systemName: "forward.fill", label: vm.isLastPage ? "Finish" : "Next", enabled: true) { vm.goNext() }
            }
            if vm.isLastPage {
                BigKidButton(text: "🎉 Finish story", emoji: nil) { vm.goNext() }
                    .frame(maxWidth: 520)
            }
            Text(repository.language == .patois ? "🇯🇲 Patois" : "🇬🇧 English")
                .font(.heroLabelMedium)
                .foregroundStyle(Color.themeOnSurfaceVariant)
        }
    }

    private func roundButton(systemName: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 24, weight: .bold))
                .frame(width: 64, height: 64)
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

/// Celebration shown when the last page finishes and the badge is earned.
public struct BadgeEarnedOverlay: View {
    public let hero: Hero
    public let vm: StoryPlayerViewModel
    public var onSeeBadges: () -> Void

    public init(hero: Hero, vm: StoryPlayerViewModel, onSeeBadges: @escaping () -> Void) {
        self.hero = hero
        self.vm = vm
        self.onSeeBadges = onSeeBadges
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            ConfettiOverlayView(seed: ConfettiOverlayView.seed(for: hero.id))
            VStack(spacing: 16) {
                Text(hero.badgeSymbol).font(.system(size: 88)).accessibilityHidden(true)
                Text("You earned a badge!").font(.heroHeadlineLarge).foregroundStyle(Color.themeOnSurface)
                Text(hero.badgeName)
                    .font(.heroTitleLarge.weight(.black))
                    .foregroundStyle(Color.heroGreenDark)
                Text(hero.keyMessage)
                    .font(.heroBodyLarge)
                    .foregroundStyle(Color.themeOnSurfaceVariant)
                    .multilineTextAlignment(.center)
                BigKidButton(text: "See my badges", emoji: "🏆") { onSeeBadges() }
                KidOutlinedButton(text: "Listen again", emoji: "🔊") { vm.listenAgain() }
                Button("Keep looking around") { vm.dismissBadge() }
                    .font(.heroLabelLarge)
                    .foregroundStyle(Color.themePrimary)
            }
            .padding(28)
            .frame(maxWidth: 520)
            .background(Color.themeSurface)
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .padding(24)
        }
    }
}
