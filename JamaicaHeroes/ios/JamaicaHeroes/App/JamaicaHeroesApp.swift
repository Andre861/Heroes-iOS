import HeroesCore
import SwiftUI

/// App entry point — owns the DI container and NavigationStack routing,
/// replacing MainActivity + HeroesNavHost on Android.
@main
struct JamaicaHeroesApp: App {
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .environment(container.repository)
                .environment(container.router)
        }
    }
}

/// Root NavigationStack mirroring HeroesNavHost.
struct RootView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router

    var body: some View {
        NavigationStack(path: Binding(
            get: { router.path },
            set: { router.path = $0 }
        )) {
            HeroListView()
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .story(let heroId):
                        StoryPlayerView(heroId: heroId)
                    case .rewards:
                        RewardsView()
                    case .settings:
                        SettingsView()
                    }
                }
        }
        .tint(Color.themePrimary)
    }
}
