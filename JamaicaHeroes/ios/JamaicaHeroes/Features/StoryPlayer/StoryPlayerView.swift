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

    public func replayNarration() {
        guard repository.narrationEnabled else { return }
        let language: StorySpeech = repository.language == .patois ? .patois : .english
        isPlaying = true
        narrator.speak(text: hero.caption(for: scene, language: repository.language), language: language)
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

/// Four-page bilingual story reader with on-device narration and read-along
/// captions — 1:1 port of Android StoryPlayerScreen. Every page shows the
/// full JIS portrait (PortraitSpread) with the page label and, when captions
/// are on, the caption card beneath it.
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
        .navigationTitle(repository.hero(byId: heroId)?.name ?? "Story")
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 4) {
                    Button {
                        repository.setLanguage(repository.language == .patois ? .english : .patois)
                    } label: {
                        Text(repository.language == .patois ? "EN" : "PAT")
                            .font(.heroLabelLarge.weight(.bold))
                            .frame(minWidth: 48, minHeight: 48)
                    }
                    .accessibilityLabel(repository.language == .patois ? "Switch to English" : "Switch to Jamaican Patois")
                    .accessibilityValue(repository.language == .patois ? "Jamaican Patois" : "English")

                    Button {
                        repository.setCaptionsEnabled(!repository.captionsEnabled)
                    } label: {
                        Image(repository.captionsEnabled ? "ic_kid_captions" : "ic_kid_captions_off")
                            .renderingMode(.template)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 24, height: 24)
                            .frame(width: 48, height: 48)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Captions")
                    .accessibilityAddTraits(repository.captionsEnabled ? [.isButton, .isSelected] : .isButton)
                }
            }
        }
    }

    @ViewBuilder
    private func content(hero: Hero, vm: StoryPlayerViewModel) -> some View {
        ZStack {
            VStack(spacing: 0) {
                pager(hero: hero, vm: vm)
                controls(hero: hero, vm: vm)
            }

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
                PortraitSpreadView(
                    hero: hero,
                    detailReserve: repository.captionsEnabled ? 132 : 38
                ) {
                    VStack(spacing: 8) {
                        Text("Page \(scene.page) of \(hero.scenes.count)")
                            .font(.heroLabelLarge)
                            .foregroundStyle(Color.themePrimary)
                        if repository.captionsEnabled {
                            Text(hero.caption(for: scene, language: repository.language))
                                .font(.heroBodyLarge)
                                .foregroundStyle(Color.themeOnSurfaceVariant)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: 540)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color.themeSurfaceVariant)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(minHeight: 0, maxHeight: .infinity)
    }

    private func controls(hero: Hero, vm: StoryPlayerViewModel) -> some View {
        let narrationOn = repository.narrationEnabled
        return HStack(spacing: 6) {
            TonalIconButton(icon: "ic_kid_back", label: "Previous page", enabled: !vm.isFirstPage) { vm.goPrevious() }

            TonalIconButton(icon: "ic_kid_replay", label: "Replay narration") { vm.replayNarration() }

            Button {
                repository.setNarrationEnabled(!narrationOn)
            } label: {
                Image(narrationOn ? "ic_kid_listen" : "ic_kid_mute")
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
            .accessibilityLabel("Auto narration")
            .accessibilityValue(narrationOn ? "On" : "Off")
            .accessibilityAddTraits(narrationOn ? [.isButton, .isSelected] : .isButton)

            Button {
                vm.goNext()
            } label: {
                Text(vm.isLastPage ? "Earn badge!" : "Next page")
                    .font(.heroBodyLarge.weight(.bold))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .background(Color.heroGreen)
            .foregroundStyle(Color.white)
            .clipShape(Capsule())
            .accessibilityLabel(vm.isLastPage ? "Earn badge" : "Next page")
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .background(Color.themeBackground)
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
