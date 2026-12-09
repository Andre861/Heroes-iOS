# Heroes of Jamaica — iOS 1:1 Port Implementation Plan

## 1. Executive Summary & Scope

This document defines the complete engineering plan for a **1:1 native iOS (iPhone & iPad) port** of **Heroes of Jamaica**, an offline-first educational app for children ages 4–6 that teaches Jamaica's seven National Heroes and Heroine through JIS portraits, four-page bilingual stories (English and Jamaican Patois), on-device narration, read-along captions, collectible badges, and an unlockable National Heroes Day Parade finale.

### Technology Stack & Platform Targets

| Property | Decision | Rationale / Android Parity |
| --- | --- | --- |
| **Language** | Swift 5.10 (Swift 6 strict-concurrency compatible) | Modern value-type safety, `@MainActor` isolation, `Sendable` domain models |
| **UI Framework** | SwiftUI | 1:1 declarative parity with Jetpack Compose (Material 3) |
| **State & Observation** | Observation framework (`@Observable`) | Replaces Kotlin `StateFlow` + `collectAsStateWithLifecycle()` |
| **Audio / Narration** | `AVFoundation` (`AVSpeechSynthesizer`, `AVAudioSession`) | Native offline TTS parity with `android.speech.tts.TextToSpeech` |
| **Persistence** | `UserDefaults` behind `ProgressStore` protocol | Lightweight offline persistence parity with Jetpack DataStore Preferences |
| **Minimum Deployment Target** | **iOS 17.0** | Enables `@Observable`, `.toolbar(.hidden, for: .navigationBar)`, SwiftUI `Canvas` + `TimelineView`, and clean `NavigationStack` without legacy workarounds |
| **Device Family** | Universal (`TARGETED_DEVICE_FAMILY = "1,2"`, iPhone + iPad) | Matches Android's adaptive `PortraitSpread` layout for phones, tablets, and split windows |
| **Supported Orientations** | iPhone: Portrait, Landscape Left, Landscape Right; iPad: All 4 orientations | Matches `android:screenOrientation="fullSensor"` and `configChanges="orientation\|screenSize\|..."` |
| **Third-Party Dependencies** | **None (0 external packages)** | Matches Android's zero-ads, zero-tracking, offline, tiny-footprint posture |

### App Metadata & Privacy Guarantee

* **Display Name (`CFBundleDisplayName`):** `Heroes of Jamaica` (Debug configuration: `Heroes of Jamaica (Debug)`)
* **Bundle Identifier (`PRODUCT_BUNDLE_IDENTIFIER`):** `com.jamaica.heroes` (Debug configuration: `com.jamaica.heroes.debug`)
* **Marketing Version (`MARKETING_VERSION`):** `1.0.0`
* **Build Number (`CURRENT_PROJECT_VERSION`):** `1`
* **Offline & Privacy Posture:** Zero network entitlements, zero `ATS` exceptions, zero analytics/crash SDKs, zero ads, and zero bundled audio files. All progress and settings remain strictly on-device.

---

## 2. Android-to-iOS Architecture & Module Mapping

The iOS port lives alongside the Android app in an `ios/` subdirectory at the repository root, cleanly preserving Android's separation of `core`, `shared`, `feature/*`, and `app` via a local Swift Package (`HeroesCore`) and an Xcode app target (`JamaicaHeroes`).

### Directory Layout

```text
JamaicaHeroes/
├── ios/
│   ├── project.yml                                 # XcodeGen manifest generating JamaicaHeroes.xcodeproj
│   ├── JamaicaHeroes.xcodeproj/                    # Checked-in or generated Xcode project
│   ├── Packages/
│   │   └── HeroesCore/
│   │       ├── Package.swift                       # Pure Swift package (iOS 17+, macOS 14+ for fast `swift test`)
│   │       ├── Sources/HeroesCore/
│   │       │   ├── Models/
│   │       │   │   ├── Hero.swift                  # Backdrop, StoryLanguage, HeroScene, Hero
│   │       │   │   └── Progress.swift              # Progress snapshot & completion math
│   │       │   ├── Roster/
│   │       │   │   └── HeroesRoster.swift          # Canonical 7 heroes + verbatim EN/PAT copy
│   │       │   └── Data/
│   │       │       ├── ProgressStore.swift         # Protocol + UserDefaultsProgressStore
│   │       │       └── HeroRepository.swift        # @MainActor @Observable single source of truth
│   │       └── Tests/HeroesCoreTests/
│   │           ├── HeroesRosterTest.swift          # 10 tests ported 1:1 from HeroesRosterTest.kt
│   │           ├── ProgressTest.swift              # 6 tests ported 1:1 from ProgressTest.kt
│   │           └── UserDefaultsProgressStoreTests.swift
│   ├── JamaicaHeroes/
│   │   ├── App/
│   │   │   ├── JamaicaHeroesApp.swift              # @main entry point & scenePhase wiring
│   │   │   ├── AppContainer.swift                  # Lightweight DI container replacing CoreModule
│   │   │   ├── AppRouter.swift                     # Typed NavigationStack router replacing HeroesNavHost
│   │   │   └── PrivacyInfo.xcprivacy               # Required Privacy Manifest (UserDefaults CA92.1)
│   │   ├── Shared/
│   │   │   ├── Theme/
│   │   │   │   └── HeroTheme.swift                 # Colors, semantic tokens, typography scale
│   │   │   ├── Artwork/
│   │   │   │   ├── HeroPortraitView.swift          # Uncropped JIS portrait + credit + fallback
│   │   │   │   └── HeroArtworkView.swift           # Procedural Canvas scenery, SceneThumb, JamaicaRibbon
│   │   │   ├── Audio/
│   │   │   │   └── Narrator.swift                  # StoryNarrating protocol + AVSpeechSynthesizerNarrator
│   │   │   └── UI/
│   │   │       ├── PortraitSpreadView.swift        # Adaptive portrait/detail GeometryReader layout
│   │   │       └── Components.swift                # BigKidButton, KidOutlinedButton, TonalIconButton, ProgressRingView, BadgeChipView, ConfettiOverlayView, BigEmojiView, SectionHeaderView
│   │   ├── Features/
│   │   │   ├── HeroList/
│   │   │   │   ├── HeroListViewModel.swift
│   │   │   │   └── HeroListView.swift
│   │   │   ├── StoryPlayer/
│   │   │   │   ├── StoryPlayerViewModel.swift
│   │   │   │   └── StoryPlayerView.swift           # Includes BadgeEarnedOverlay
│   │   │   ├── Rewards/
│   │   │   │   ├── RewardsViewModel.swift
│   │   │   │   ├── RewardsView.swift
│   │   │   │   └── ParadeView.swift
│   │   │   └── Settings/
│   │   │       ├── SettingsViewModel.swift
│   │   │       └── SettingsView.swift
│   │   └── Resources/
│   │       ├── Assets.xcassets/                    # Color sets, AppIcon, 7 portraits, 9 SVG template icons
│   │       ├── Localizable.xcstrings               # Portrait credit & accessibility format strings
│   │       └── Info.plist
│   ├── JamaicaHeroesTests/                         # ViewModel & Narrator unit tests
│   └── JamaicaHeroesUITests/                       # XCUITest E2E suite porting .verify/*.ps1
└── IOS_PORT_IMPLEMENTATION_PLAN.md                 # This document
```

### Complete File-by-File Mapping

| Android Module / File | iOS Equivalent | Notes |
| --- | --- | --- |
| `app/.../JamaicaHeroesApp.kt` | `App/JamaicaHeroesApp.swift` | Root `@main` `App` owning `AppContainer` and `AppRouter` |
| `app/.../MainActivity.kt` | `App/JamaicaHeroesApp.swift` (`WindowGroup`) | Edge-to-edge safe areas handled natively by SwiftUI |
| `app/.../navigation/HeroesNavHost.kt` | `App/AppRouter.swift` | `NavigationStack(path:)` with `enum AppRoute: Hashable` |
| `core/.../di/CoreModule.kt` | `App/AppContainer.swift` | `@MainActor` container injected via `.environment()` |
| `core/.../model/Hero.kt` | `HeroesCore/.../Models/Hero.swift` | `Backdrop`, `StoryLanguage`, `HeroScene`, `Hero` |
| `core/.../model/Progress.kt` | `HeroesCore/.../Models/Progress.swift` | Immutable `Progress` struct with identical completion math |
| `core/.../HeroesRoster.kt` | `HeroesCore/.../Roster/HeroesRoster.swift` | Verbatim 7-hero roster, scenes, badges, accents |
| `core/.../data/ProgressDataStore.kt` | `HeroesCore/.../Data/ProgressStore.swift` | `ProgressStore` protocol + `UserDefaultsProgressStore` |
| `core/.../data/HeroRepository.kt` | `HeroesCore/.../Data/HeroRepository.swift` | `@MainActor @Observable` state holder & mutators |
| `shared/.../theme/JamaicaHeroesTheme.kt` | `Shared/Theme/HeroTheme.swift` | Light/dark semantic color tokens + typography modifiers |
| `shared/.../artwork/HeroPortrait.kt` | `Shared/Artwork/HeroPortraitView.swift` | Uncropped `700/711` JIS portraits + `isHistoricalLikeness` credit |
| `shared/.../artwork/HeroArtwork.kt` | `Shared/Artwork/HeroArtworkView.swift` | 12 procedural `Canvas` palettes, sun, clouds, hills, ribbon |
| `shared/.../audio/Narrator.kt` | `Shared/Audio/Narrator.swift` | `AVSpeechSynthesizer` + `AVAudioSession` + `StorySpeech` |
| `shared/.../ui/PortraitSpread.kt` | `Shared/UI/PortraitSpreadView.swift` | `GeometryReader` adaptive stacked vs side-by-side layout |
| `shared/.../ui/Components.kt` | `Shared/UI/Components.swift` | Buttons, `ProgressRingView`, `BadgeChipView`, `ConfettiOverlayView`, etc. |
| `feature/hero_list/*` | `Features/HeroList/*` | Carousel screen + `HeroListViewModel` |
| `feature/story_player/*` | `Features/StoryPlayer/*` | 4-page story reader + auto-TTS + `BadgeEarnedOverlay` |
| `feature/rewards/*` | `Features/Rewards/*` | Badge gallery + `ParadeView` finale at 7/7 |
| `feature/settings/*` | `Features/Settings/*` | Language, audio toggles, reset alert, about card |
| `core/src/test/.../*.kt` | `HeroesCoreTests/*.swift` | All 16 core tests + store tests |
| `.verify/*.ps1` | `JamaicaHeroesUITests/*.swift` | Automated XCUITest walkthroughs |

### Dependency Injection & State Flow Mapping

* **Hilt (`@Singleton` / `@HiltViewModel`) $\rightarrow$ `@MainActor AppContainer`:**
  * `AppContainer` instantiates `UserDefaultsProgressStore(defaults: .standard)`, `HeroRepository(store: store)`, and a `NarratorFactory` closure (`() -> any StoryNarrating`) so tests can inject a mock store and mock narrator.
  * `AppContainer` is attached to the root `NavigationStack` with `.environment(container)`.
* **Kotlin `StateFlow<UiState>` $\rightarrow$ `@MainActor @Observable`:**
  * `HeroListViewModel`, `RewardsViewModel`, and `SettingsViewModel` derive computed state directly from `HeroRepository` properties (`repository.progress`, `repository.language`, etc.), so SwiftUI automatically re-renders views whenever `UserDefaultsProgressStore` updates the repository.
  * `StoryPlayerViewModel` mirrors Android's snapshot-on-open behavior (`repository.language` / `captionsEnabled` / `narrationEnabled` read at `init` into mutable `StoryUiState`, while user toggles inside the player update both local `StoryUiState` and persist back to `HeroRepository`).

---

## 3. Design System, Typography & Asset Migration (1:1 Fidelity)

### Color Palette (`Assets.xcassets/Colors/`)

Every color below must be defined as a Color Set in `Assets.xcassets` with explicit **Any Appearance (Light)** and **Dark Appearance** hex values matching `JamaicaHeroesTheme.kt` and `app/src/main/res/values/colors.xml`.

#### Fixed Brand Constants

| Token | Hex | Usage |
| --- | --- | --- |
| `heroGreen` | `#1B7A3D` | Primary brand green, buttons, selected language pill, `YOU DID IT!` |
| `heroGreenDark` | `#0E4A24` | Dark green gradient stop on `ParadeView`, light `onPrimaryContainer` |
| `heroGold` | `#F2B705` | Secondary gold, `ProgressRingView`, sun, `ParadeView` headline & CTA |
| `heroBlack` | `#14110F` | Light text primary, ribbon middle stripe, `ParadeView` bottom gradient stop |
| `heroParchment` | `#FFF8E7` | Light background, `BadgeEarnedOverlay` card background |
| `heroRed` | `#C0392B` | Error/tertiary accent, confetti |
| `heroSky` | `#7EC8E3` | Sky decorative constant |
| `heroSea` | `#2E86C1` | Sea decorative constant, confetti |
| `heroClay` | `#B9770E` | Clay decorative constant |

#### Adaptive Semantic Tokens (Light / Dark)

| Semantic Token | Light Hex | Dark Hex | Usage |
| --- | --- | --- | --- |
| `themePrimary` | `#1B7A3D` | `#7FD99B` | Primary buttons, active page dot, headings, accent labels |
| `themeOnPrimary` | `#FFFFFF` | `#14110F` | Text/icons on `themePrimary` |
| `themePrimaryContainer` | `#CDEBD6` | `#0E4A24` | Container accents |
| `themeOnPrimaryContainer` | `#0E4A24` | `#FFFFFF` | Text on `themePrimaryContainer` |
| `themeSecondary` | `#F2B705` | `#F2B705` | Gold highlights |
| `themeOnSecondary` | `#14110F` | `#14110F` | Text on `themeSecondary` |
| `themeSecondaryContainer` | `#FFE9A3` | `#4A3C12` | `TonalIconButton` fill (matches M3 `FilledTonalIconButton`) |
| `themeOnSecondaryContainer` | `#14110F` | `#FFE9A3` | Icon tint inside `TonalIconButton` |
| `themeTertiary` | `#C0392B` | `#FF8A7A` | Tertiary accents |
| `themeOnTertiary` | `#FFFFFF` | `#14110F` | Text on `themeTertiary` |
| `themeBackground` | `#FFF8E7` | `#12140F` | Screen background & bottom control bar |
| `themeOnBackground` | `#14110F` | `#F2EDE0` | Primary body/title text on background |
| `themeSurface` | `#FFFFFF` | `#1D211A` | Cards, portrait frame, settings cards, earned `BadgeRow` |
| `themeOnSurface` | `#14110F` | `#F2EDE0` | Text on `themeSurface` |
| `themeSurfaceVariant` | `#F0E6CC` | `#2C3128` | Caption box, locked `BadgeRow`, rewards back circle & footer card |
| `themeOnSurfaceVariant` | `#4A4238` | `#D9D3C4` | Caption text, portrait credit, subtitles |
| `themeOutline` | `#79747E` | `#938F99` | Inactive carousel dots, `KidOutlinedButton` border |
| `themeOutlineVariant` | `#CAC4D0` | `#49454F` | `HeroPortraitView` 1pt frame border |
| `themeError` | `#C0392B` | `#F2B8B5` | Destructive confirmation action |

> **Badge Overlay Scrim & Card Parity:** In `StoryPlayerScreen.kt`, `BadgeEarnedOverlay` intentionally uses a fixed dark green-tinted scrim (`Color(0xE60E1A12)` = `#0E1A12` at 90% opacity) and a fixed parchment card (`#FFF8E7`) with `#1B7A3D` header, `#14110F` badge title, and `#4A4238` key message regardless of Light/Dark mode. Replicate those exact fixed colors on iOS.

### Typography Scale (`HeroTypography`)

Use San Francisco (`.default` system sans-serif) with `.relativeTo(...)` `Font.TextStyle` mappings so Dynamic Type works cleanly while matching Android's `sp` sizes at the default scale:

| Android Style | Point Size | Weight | Line Height (Line Spacing) | Dynamic Type Anchor |
| --- | --- | --- | --- | --- |
| `displayLarge` | 48pt | `.black` | 54pt (`lineSpacing: 6`) | `.largeTitle` |
| `headlineLarge` | 34pt | `.heavy` | 40pt (`lineSpacing: 6`) | `.largeTitle` |
| `headlineMedium` | 28pt | `.bold` | 34pt (`lineSpacing: 6`) | `.title` |
| `titleLarge` | 23pt | `.bold` | 30pt (`lineSpacing: 7`) | `.title2` |
| `titleMedium` | 20pt | `.semibold` | 26pt (`lineSpacing: 6`) | `.title3` |
| `bodyLarge` | 20pt | `.medium` | 30pt (`lineSpacing: 10`) | `.body` |
| `bodyMedium` | 17pt | `.regular` | 26pt (`lineSpacing: 9`) | `.callout` |
| `labelLarge` | 18pt | `.bold` | 24pt (`lineSpacing: 6`) | `.headline` |
| `labelMedium` | 12pt | `.medium` | 16pt (`lineSpacing: 4`) | `.caption` |

### Image, Vector Icon & App Icon Migration

1. **7 JIS Portraits (JPEG):**
   * Copy directly from `shared/src/main/res/drawable-nodpi/` into `Assets.xcassets/Portraits/<name>.imageset/` as **Single Scale / Universal** JPEG assets (do not recompress or crop; all 7 files are `700 × 711 px`, aspect ratio `700.0 / 711.0`):
     * `portrait_nanny.jpg` (`isHistoricalLikeness = true`)
     * `portrait_sharpe.jpg` (`isHistoricalLikeness = true`)
     * `portrait_garvey.jpg` (`isHistoricalLikeness = false`)
     * `portrait_gordon.jpg` (`isHistoricalLikeness = false`)
     * `portrait_bogle.jpg` (`isHistoricalLikeness = true`)
     * `portrait_manley.jpg` (`isHistoricalLikeness = false`)
     * `portrait_bustamante.jpg` (`isHistoricalLikeness = false`)

2. **9 Custom Vector Icons (Android VectorDrawable $\rightarrow$ SVG Template Image Sets):**
   * Convert each `24 × 24` viewport XML drawable in `shared/src/main/res/drawable/` into a `24 × 24` SVG (`stroke="#000000"`, `fill="none"`, `stroke-width="1.9"`, `stroke-linecap="round"`, `stroke-linejoin="round"`) and place in `Assets.xcassets/Icons/` with `preserves-vector-representation: true` and `template-rendering-intent: template`:

   | Asset Name | Android `autoMirrored` | iOS `language-direction` | Vector Path (`24 × 24` viewBox) |
   | --- | --- | --- | --- |
   | `ic_kid_back` | `true` | `left-to-right` (mirrors in RTL) | `M20,12L4,12M10,6L4,12L10,18` |
   | `ic_kid_next` | `true` | `left-to-right` (mirrors in RTL) | `M4,12L20,12M14,6L20,12L14,18` |
   | `ic_kid_listen` | `true` | `left-to-right` (mirrors in RTL) | `M11,5L6,9L3,9L3,15L6,15L11,19ZM15,9C17,10.5 17,13.5 15,15M18,6C22,9 22,15 18,18` |
   | `ic_kid_mute` | `true` | `left-to-right` (mirrors in RTL) | `M11,5L6,9L3,9L3,15L6,15L11,19ZM15,9L21,15M21,9L15,15` |
   | `ic_kid_replay` | `true` | `left-to-right` (mirrors in RTL) | `M11,3L7,7L11,11M7,7L13,7A7,7 0,1 1,6 14` |
   | `ic_kid_captions` | `false` | omit (fixed) | `M4,5L20,5Q21,5 21,6L21,18Q21,19 20,19L4,19Q3,19 3,18L3,6Q3,5 4,5ZM10,10L7,10L7,14L10,14M17,10L14,10L14,14L17,14` |
   | `ic_kid_captions_off` | `false` | omit (fixed) | `M8,5L20,5Q21,5 21,6L21,17M16,19L4,19Q3,19 3,18L3,8M17,10L14,10L14,12M10,14L7,14L7,11M3,3L21,21` |
   | `ic_kid_settings` | `false` | omit (fixed) | `M12,8.5A3.5,3.5 0,1 0,12 15.5A3.5,3.5 0,1 0,12 8.5ZM10,3L14,3L14.6,5.6L16.1,6.5L18.7,5.8L20.7,9.2L18.8,11L18.8,13L20.7,14.8L18.7,18.2L16.1,17.5L14.6,18.4L14,21L10,21L9.4,18.4L7.9,17.5L5.3,18.2L3.3,14.8L5.2,13L5.2,11L3.3,9.2L5.3,5.8L7.9,6.5L9.4,5.6Z` |
   | `ic_kid_star` | `false` | omit (fixed) | `M12,3L14.8,8.7L21,9.6L16.5,14L17.6,20.2L12,17.3L6.4,20.2L7.5,14L3,9.6L9.2,8.7Z` |

3. **App Icon (`Assets.xcassets/AppIcon.appiconset`):**
   * Render from `app/src/main/res/drawable/ic_launcher_background.xml` + `ic_launcher_foreground.xml` on a `108 × 108` coordinate grid scaled to `1024 × 1024 px` PNG (opaque, no alpha channel for App Store compliance):
     * Background rect: `#1B7A3D` (`0,0,108,108`)
     * Outer star path (`#F2B705`): `M54,18L62.5,44H90L67.8,59.6L76.2,85.6L54,70L31.8,85.6L40.2,59.6L18,44H45.5Z`
     * Inner star path (`#14110F`): `M54,30L59.2,45.5H75.4L62.3,55L67.1,70.5L54,61.4L40.9,70.5L45.7,55L32.6,45.5H48.8Z`
   * Note: Scale the adaptive-icon safe zone slightly (~1.12× around center `(54, 54)`) or keep `108×108` directly so the star sits generously inside iOS's rounded-squircle mask without clipping tips.

4. **Localization Strings (`Localizable.xcstrings`):**
   * Mirror `shared/src/main/res/values/portrait_strings.xml` verbatim (note `%1$s` $\rightarrow$ `%@`):
     * `jis_portrait_credit`: `"Source: Jamaica Information Service"`
     * `jis_portrait_description`: `"Portrait of %@, from the Jamaica Information Service"`
     * `jis_likeness_credit`: `"Historical likeness · Jamaica Information Service"`
     * `jis_likeness_description`: `"Historical likeness of %@, from the Jamaica Information Service"`

---

## 4. Core Domain Layer (`HeroesCore` Swift Package)

`HeroesCore` contains zero UIKit/SwiftUI view code so it can be compiled and tested with `swift test` in milliseconds.

### Models (`Hero.swift`)

```swift
public enum Backdrop: String, CaseIterable, Sendable {
    case blueMountains = "BLUE_MOUNTAINS"
    case jungle = "JUNGLE"
    case village = "VILLAGE"
    case sea = "SEA"
    case plantation = "PLANTATION"
    case townSquare = "TOWN_SQUARE"
    case church = "CHURCH"
    case courtroom = "COURTROOM"
    case harbour = "HARBOUR"
    case podium = "PODIUM"
    case parade = "PARADE"
    case school = "SCHOOL"
}

public enum StoryLanguage: String, CaseIterable, Sendable {
    case english = "ENGLISH"
    case patois = "PATOIS"
}

public struct HeroScene: Hashable, Sendable {
    public let page: Int
    public let captionEng: String
    public let captionPat: String
    public let symbol: String
    public let backdrop: Backdrop
}

public struct Hero: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let title: String
    public let heroine: Bool
    public let keyMessage: String
    public let badgeSymbol: String
    public let badgeName: String
    public let accentARGB: UInt32
    public let scenes: [HeroScene]

    public var displayName: String {
        heroine ? "\(name) (Heroine)" : name
    }

    public func caption(for scene: HeroScene, language: StoryLanguage) -> String {
        switch language {
        case .english: return scene.captionEng
        case .patois: return scene.captionPat
        }
    }

    public func narration(in language: StoryLanguage) -> String {
        scenes.map { caption(for: $0, language: language) }.joined(separator: " ")
    }
}
```

### Canonical Roster (`HeroesRoster.swift`)

Copy every `captionEng`, `captionPat`, `keyMessage`, `symbol`, `backdrop`, `badgeSymbol`, `badgeName`, and `accentARGB` **verbatim** from `core/src/main/java/com/jamaica/heroes/core/HeroesRoster.kt` (do not paraphrase or alter dates/wording; see `docs/content-sources.md` for historical verification).

| Order | `id` | `name` | `title` | `heroine` | `badgeSymbol` & `badgeName` | `accentARGB` | Verified Anchor Term (EN & PAT) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `nanny` | `Nanny` | `Nanny of the Maroons` | `true` | `🪶` `Freedom Feather` | `0xFF1B7A3D` | Page 1: `"Windward Maroons"` |
| 2 | `sharpe` | `Samuel Sharpe` | `Samuel Sharpe` | `false` | `⭐` `Justice Star` | `0xFFC0392B` | Page 2: `"1831"` |
| 3 | `garvey` | `Marcus Garvey` | `Marcus Mosiah Garvey` | `false` | `👑` `Dream Crown` | `0xFF14110F` | Page 2: `"1914"` |
| 4 | `gordon` | `George William Gordon` | `George William Gordon` | `false` | `⚖️` `Kind Heart Medal` | `0xFF2E86C1` | Page 2: `"House of Assembly"` |
| 5 | `bogle` | `Paul Bogle` | `Paul Bogle` | `false` | `🕊️` `Freedom Bell` | `0xFFB9770E` | Page 3: `"1865"` |
| 6 | `manley` | `Norman Manley` | `Norman Washington Manley` | `false` | `📜` `Nation Builder Scroll` | `0xFF6C3483` | Page 2: `"1938"` |
| 7 | `bustamante` | `Alexander Bustamante` | `Sir Alexander Bustamante` | `false` | `🔧` `Labour Wrench` | `0xFFCB4335` | Page 3: `"1962"` |

Static helpers on `HeroesRoster`:
* `public static let all: [Hero]` (7 items)
* `public static var count: Int { all.count }` (7)
* `public static var totalBadges: Int { all.count }` (7)
* `public static func hero(byId id: String) -> Hero?`
* `public static func requireHero(_ id: String) -> Hero`

### Progress Model (`Progress.swift`)

Replicate `Progress.kt` line-for-line in Swift:
* `public struct Progress: Equatable, Sendable`
  * `public let completedIds: Set<String>`
  * `public let seenIds: Set<String>`
  * `public var completedCount: Int { completedIds.filter { HeroesRoster.hero(byId: $0) != nil }.count }`
  * `public var totalCount: Int { HeroesRoster.count }`
  * `public var percent: Int { totalCount == 0 ? 0 : (completedCount * 100) / totalCount }` (integer floor division: 1/7 = `14`, 3/7 = `42`, 7/7 = `100`)
  * `public var allComplete: Bool { completedCount == totalCount }`
  * `public func isCompleted(_ heroId: String) -> Bool`
  * `public func isSeen(_ heroId: String) -> Bool`
  * `public func markingSeen(_ heroId: String) -> Progress`
  * `public func markingCompleted(_ heroId: String) -> Progress` (adds to both `completedIds` and `seenIds`)

### Persistence (`ProgressStore.swift`) & `HeroRepository.swift`

Define an injectable `ProgressStore` protocol so unit tests can use an isolated `UserDefaults(suiteName:)` or an in-memory mock:

```swift
public protocol ProgressStore: Sendable {
    func loadProgress() -> Progress
    func loadLanguage() -> StoryLanguage
    func loadCaptionsEnabled() -> Bool
    func loadNarrationEnabled() -> Bool
    func loadSoundEffectsEnabled() -> Bool

    func markSeen(_ heroId: String)
    func markCompleted(_ heroId: String)
    func setLanguage(_ language: StoryLanguage)
    func setCaptionsEnabled(_ enabled: Bool)
    func setNarrationEnabled(_ enabled: Bool)
    func setSoundEffectsEnabled(_ enabled: Bool)
    func resetProgress()
}
```

`UserDefaultsProgressStore` requirements:
* **Exact Storage Keys** (matching `ProgressDataStore.kt`):
  * `"completed_hero_ids"` (`[String]` converted to/from `Set<String>`)
  * `"seen_hero_ids"` (`[String]` converted to/from `Set<String>`)
  * `"story_language"` (`StoryLanguage.rawValue`: `"ENGLISH"` / `"PATOIS"`)
  * `"captions_enabled"` (`Bool`, default **`true`**)
  * `"narration_enabled"` (`Bool`, default **`true`**)
  * `"sound_effects_enabled"` (`Bool`, default **`true`**)
* **Critical iOS Pitfall Guard:** `UserDefaults.bool(forKey:)` returns `false` when a key is unset. Always read booleans using `defaults.object(forKey: key) as? Bool ?? true` (or call `defaults.register(defaults:)` on init).
* **`resetProgress()`:** Calls `defaults.removeObject(forKey: "completed_hero_ids")` and `defaults.removeObject(forKey: "seen_hero_ids")` ONLY — language and audio settings must survive reset.

`HeroRepository`:
* `@MainActor @Observable public final class HeroRepository`
* Holds `public let heroes: [Hero] = HeroesRoster.all` and observable properties `progress`, `language`, `captionsEnabled`, `narrationEnabled`, `soundEffectsEnabled` initialized synchronously from `store` on launch (so there is zero flicker on initial render).
* Mutators (`markSeen`, `markCompleted`, `setLanguage`, `setCaptionsEnabled`, `setNarrationEnabled`, `setSoundEffectsEnabled`, `resetProgress`) update both the in-memory observable property and `store`.

---

## 5. Shared UI Components & Procedural Artwork Engine

### `HeroPortraitView.swift`

Matches `HeroPortrait.kt`:
* Portrait lookup maps `hero.id` $\rightarrow$ `(imageName: String, isHistoricalLikeness: Bool)`:
  * `"nanny"` $\rightarrow$ `("portrait_nanny", true)`
  * `"sharpe"` $\rightarrow$ `("portrait_sharpe", true)`
  * `"garvey"` $\rightarrow$ `("portrait_garvey", false)`
  * `"gordon"` $\rightarrow$ `("portrait_gordon", false)`
  * `"bogle"` $\rightarrow$ `("portrait_bogle", true)`
  * `"manley"` $\rightarrow$ `("portrait_manley", false)`
  * `"bustamante"` $\rightarrow$ `("portrait_bustamante", false)`
* Fallback: if missing, renders `HeroArtworkView(scene: hero.scenes[0], description: hero.title)` constrained to aspect ratio `700.0 / 711.0`.
* Card container:
  * Background: `themeSurface`
  * Corner radius: `16pt` (`RoundedRectangle(cornerRadius: 16)`)
  * Border: `1pt` stroke in `themeOutlineVariant`
  * Inner `VStack(spacing: 0)` with `.padding(.top, 6).padding(.horizontal, 6)`:
    * `Image(portrait.imageName)` with `.resizable().aspectRatio(700.0 / 711.0, contentMode: .fit)` (never cropped)
    * Accessibility label formatted from `jis_likeness_description` or `jis_portrait_description` with `hero.title`
    * Credit `Text` using `jis_likeness_credit` or `jis_portrait_credit`, `labelMedium`, `themeOnSurfaceVariant`, centered, `.padding(.horizontal, 6).padding(.vertical, 4)`, `.accessibilityHidden(true)`.

### `PortraitSpreadView.swift`

Exact `GeometryReader` port of `PortraitSpread.kt` so phone portrait, phone landscape, iPad, and Split View behave identically:
* Outer horizontal padding: `8pt`.
* Split condition: `let split = geo.size.width >= 540 && geo.size.width > geo.size.height * 1.35`
* **Split mode (wide & short, e.g., landscape phone or half-screen landscape):**
  * `portraitWidth = min(geo.size.width * 0.47, max(geo.size.height - 34, 136), 540)`
  * `HStack(alignment: .center, spacing: 20)` with `.padding(.vertical, 4)`:
    * Left column: `ScrollView(.vertical)` centering `HeroPortraitView` at `width: portraitWidth`
    * Right column: `ScrollView(.vertical)` centering `detail()` (`maxWidth: .infinity`)
* **Stacked mode (portrait phone / tall tablet):**
  * `portraitWidth = min(geo.size.width, max(geo.size.height - detailReserve - 32, 200), 540)`
  * `ScrollView(.vertical)` centering `VStack(spacing: 12)` with `HeroPortraitView` (`width: portraitWidth`) followed by `detail()`, `.padding(.vertical, 8)`.
* **Tap action:** When `onPortraitTap != nil`, wrap `HeroPortraitView` in a `Button` (using `.buttonStyle(.plain)`) with accessibility label `hero.title` and hint `"Open story"`.

### `HeroArtworkView.swift` (Procedural `Canvas` Scenery)

Direct port of `HeroArtwork.kt` for fallback artwork, `SceneThumbView`, and `JamaicaRibbonView`:

| Backdrop | `skyTop` | `skyBottom` | `hillFar` | `hillNear` | `ground` | `hasSun` |
| --- | --- | --- | --- | --- | --- | --- |
| `.blueMountains` | `#6FB3D9` | `#BFE3F0` | `#4A6FA5` | `#2C4A6E` | `#35502F` | `true` |
| `.jungle` | `#9FD98B` | `#F5F0A8` | `#3F8B45` | `#23612C` | `#1B4A22` | `true` |
| `.village` | `#F6CE7E` | `#FDEBB8` | `#A98055` | `#7C5B37` | `#8FA75A` | `true` |
| `.sea` | `#8FC9E8` | `#D9EEF9` | `#2E86C1` | `#1B5E86` | `#14405E` | `true` |
| `.plantation` | `#F7D77E` | `#FCEFC0` | `#8AA44E` | `#5F7A34` | `#6B6B33` | `true` |
| `.townSquare` | `#EFD9A8` | `#FBF0D6` | `#B49A6C` | `#8A7451` | `#C2B48C` | `true` |
| `.church` | `#BFD8F2` | `#EAF2FB` | `#9DA9BF` | `#6F7B92` | `#8B9A63` | `true` |
| `.courtroom` | `#D9C9E8` | `#F1E8F7` | `#8F7BA8` | `#6A5880` | `#9E8FAF` | `false` |
| `.harbour` | `#7FC4E8` | `#DDF1FA` | `#3C8FB8` | `#276B8C` | `#2C6C8A` | `true` |
| `.podium` | `#F5C86B` | `#FDE7AE` | `#C9A24A` | `#9B7C34` | `#B8A24F` | `true` |
| `.parade` | `#6EC1E4` | `#FFF1C2` | `#3E9B5F` | `#25703F` | `#2F8A4E` | `true` |
| `.school` | `#A8D8F0` | `#E9F6FD` | `#7FA96B` | `#5C8550` | `#97B96F` | `true` |

* Drawing passes in `Canvas`:
  1. Vertical linear gradient from `skyTop` to `skyBottom`.
  2. If `hasSun`: Sun at `(0.78 * w, 0.20 * h)` with `r = min(w, h) * 0.10` (`#F2B705` halo at 28% alpha with `2.1 * r`, core at 100% alpha) + 3 white cloud clusters at `(0.18, 0.14, 0.075)`, `(0.38, 0.09, 0.055)`, `(0.62, 0.17, 0.065)`.
  3. Far hills (`24` steps, `y = h * (0.60 + 0.06 * sin(i * 0.9))`, `hillFar` @ 75% alpha).
  4. Near hills (`16` steps, `y = h * (0.73 + 0.07 * sin(i * 1.4 + 2.0))`, `hillNear` @ 85% alpha).
  5. Ground rectangle (`y = 0.86 * h`, height `0.14 * h`, `ground` @ 55% alpha).
  6. Optional centered `scene.symbol` at `104pt`.
* `JamaicaRibbonView`: `120 × 12pt` three-band horizontal bar (`heroGreen`, `heroBlack`, `heroGold`).

### `ConfettiOverlayView.swift`

* Driven by `TimelineView(.animation(paused: reduceMotion))` + `Canvas` (3.2-second cycle).
* **Deterministic Seeding:** Use a deterministic 32-bit FNV-1a string hash + `SplitMix64` / `Xoroshiro` PRNG (never `String.hashValue`, which is randomized per process in Swift).
* Colors: `[heroGold, heroGreen, heroRed, heroSea, .white, Color(hex: 0xF17CB0)]`.
* `pieceCount`: `70` (badge overlay) or `110` (parade screen, seed `1962`).
* Particle math per frame (`progress = elapsed.truncatingRemainder(dividingBy: 3.2) / 3.2`):
  * `t = ((progress + piece.delay).truncatingRemainder(dividingBy: 1.0)) * piece.speed`
  * `y = t * size.height`
  * `x = size.width * (piece.xFraction + piece.drift * sin(t * 6.28))`
  * `scale = 0.7 + 0.3 * cos(t * piece.spin * 3.14)`
  * Draw rect `width = piece.size * abs(scale)`, `height = piece.size`, color at `0.92` alpha.
* When `accessibilityReduceMotion` is enabled, render a static decorative snapshot at `progress = 0.35` so celebration screens stay festive without continuous motion.

### Reusable Kid-Sized Controls (`Components.swift`)

* **`BigKidButton`**: Minimum height `64pt`, full capsule (`RoundedRectangle(cornerRadius: 32)` / `Capsule()`), optional emoji (`24pt`), `labelLarge` `.heavy` text, default fill `heroGreen` with `.white` foreground.
* **`KidOutlinedButton`**: Minimum height `60pt`, capsule outline (`1pt` `themeOutline`), optional emoji (`22pt`), `labelLarge` text in `themePrimary`.
* **`TonalIconButton`**: `52 × 52pt` circular button using `themeSecondaryContainer` fill (`#FFE9A3` light) and `themeOnSecondaryContainer` tint; dims to `0.38` opacity when disabled.
* **`ProgressRingView`**: `120 × 120pt` circular ring, stroke width `0.11 * minDimension`, track `.white.opacity(0.30)`, active arc `heroGold` from `-90°`, center text `"\(completed)/\(total)"` + `"badges"`.
* **`BadgeChipView`**, **`BigEmojiView`**, **`SectionHeaderView`**: Direct 1:1 styling parity with `Components.kt`.

---

## 6. Audio & Text-to-Speech Narration Engine (`Narrator.swift`)

### Protocol Abstraction

Define a `@MainActor` protocol so real recorded MP3/M4A narration can replace TTS in the future without touching UI code (matching Android's `Narrator` contract):

```swift
public enum StorySpeech: Sendable {
    case english
    case patois
}

@MainActor
public protocol StoryNarrating: AnyObject {
    var isAvailable: Bool { get }
    var onFinished: (@MainActor () -> Void)? { get set }
    func speak(text: String, language: StorySpeech)
    func stop()
    func shutdown()
}
```

### `AVSpeechSynthesizerNarrator` Implementation Rules

1. **Audio Session Configuration:**
   * Configure `AVAudioSession.sharedInstance()` with `.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])` and `.setActive(true)` before speaking.
   * **Why:** Kids frequently have the iPhone side mute switch toggled on; `.playback` ensures spoken stories are still audible when the child taps *Listen* or *Replay*.
   * Observe `AVAudioSession.interruptionNotification` to stop cleanly on phone calls or Siri activation.

2. **Voice Resolution:**
   * For `.patois`: inspect `AVSpeechSynthesisVoice.speechVoices()` for `voice.language == "en-JM"` (case-insensitive); if unavailable on the device, fall back to `AVSpeechSynthesisVoice(language: "en-US")` or first `"en-*"` voice.
   * For `.english`: `AVSpeechSynthesisVoice(language: "en-US")` (fallback to any `"en-*"` voice).
   * `isAvailable`: `true` if `AVSpeechSynthesisVoice.speechVoices()` contains at least one voice; if `false`, degrade silently (captions carry the story).

3. **Speech Rate & Pitch Calibration (Critical iOS Calibration):**
   * Android `TextToSpeech.setSpeechRate(1.0f)` equals normal speed, whereas iOS `AVSpeechUtteranceDefaultSpeechRate` is **`0.5`** on a `0.0...1.0` scale!
   * Set:
     * `utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (language == .patois ? 0.92 : 0.90)`
     * `utterance.pitchMultiplier = 1.06`
     * **Never** pass raw `0.90` directly to `utterance.rate` — that would speak at nearly 2× speed.

4. **Utterance Tracking & Cancellation Safety:**
   * Store `private weak var activeUtterance: AVSpeechUtterance?` (or `ObjectIdentifier`) whenever `speak` starts a new utterance after calling `synthesizer.stopSpeaking(at: .immediate)`.
   * In `AVSpeechSynthesizerDelegate`:
     * `speechSynthesizer(_:didCancel:)`: clear `activeUtterance` if matching and **never** fire `onFinished`.
     * `speechSynthesizer(_:didFinish:)`: verify `utterance === activeUtterance` on `@MainActor`, clear `activeUtterance`, and only then invoke `onFinished?()`. This prevents a cancelled or stale utterance from auto-advancing the wrong page.

5. **Lifecycle Teardown:**
   * `StoryPlayerView` calls `narrator.stop()` / `narrator.shutdown()` in `.onDisappear` and whenever `@Environment(\.scenePhase)` leaves `.active` so narration never plays over other apps or after navigating away.

---

## 7. Navigation Architecture (`AppRouter.swift`)

Model the exact route graph from `HeroesNavHost.kt` using `NavigationStack`:

```swift
public enum AppRoute: Hashable {
    case story(heroId: String)
    case rewards
    case settings
}

@MainActor @Observable
public final class AppRouter {
    public var path: [AppRoute] = []

    public func openHero(_ heroId: String) {
        path.append(.story(heroId: heroId))
    }

    public func openRewards() {
        path.append(.rewards)
    }

    public func openSettings() {
        path.append(.settings)
    }

    public func openRewardsReplacingStory() {
        // Equivalent to popUpTo(HERO_LIST) + navigate(REWARDS)
        path = [.rewards]
    }

    public func openHeroFromRewards(_ heroId: String) {
        // Equivalent to popUpTo(HERO_LIST) + navigate(STORY)
        path = [.story(heroId: heroId)]
    }

    public func pop() {
        if !path.isEmpty { path.removeLast() }
    }
}
```

### Navigation Bar & Gesture Handling

* Apply `.toolbar(.hidden, for: .navigationBar)` on all destination views so the custom kid-sized top bars render identically to Android.
* **Swipe-Back vs Horizontal Pager Conflict:** Hiding the system navigation bar disables UIKit's interactive edge-pop gesture by default, which **avoids** accidental swipe-back when a child swipes left/right on page 1 of `StoryPlayerView`. Rely on the generous `48–52pt` custom Back button across all screens, matching Android's explicit top-left Back button.

---

## 8. Screen-by-Screen Detailed Specification (All 5 Views)

### Screen 1: Hero List Carousel (`HeroListView` + `HeroListViewModel`)

* **ViewModel (`HeroListViewModel`):** Reads `repository.heroes`, `repository.progress`, and `repository.language` to expose `cards: [HeroCardUiState]` (`hero`, `completed`, `seen`) and `progress`.
* **Layout Hierarchy (`VStack(spacing: 0)` on `themeBackground`):**
  1. **Top Header Row (`padding(.leading, 16).padding(.trailing, 8).padding(.top, 4)`):**
     * `"Heroes of Jamaica"` (`titleLarge`, `.black`, `themePrimary`, `.accessibilityAddTraits(.isHeader)`).
     * `Spacer()`
     * **My Badges button (`48 × 48pt`):** `ic_kid_star` tinted `themePrimary`; `accessibilityLabel("My badges")`, `accessibilityValue("\(completedCount) of \(cards.count) badges earned")`.
     * **Settings button (`48 × 48pt`):** `ic_kid_settings` tinted `themeOnBackground`; `accessibilityLabel("Grown-ups: settings")`.
  2. **Horizontal Pager (`TabView(selection: $currentPage)` with `.tabViewStyle(.page(indexDisplayMode: .never))`, `.frame(maxHeight: .infinity)`):**
     * Pages indexed `0..<cards.count`, tagged by index and keyed by `hero.id`.
     * Each page renders `PortraitSpreadView(hero: hero, detailReserve: 94, onPortraitTap: { router.openHero(hero.id) })` with `HeroName`:
       * `"National Heroine"` if `hero.heroine` else `"National Hero"` (`labelLarge`, `themePrimary`).
       * `hero.title` (`headlineMedium`, `.black`, centered, `.accessibilityAddTraits(.isHeader)`).
  3. **Bottom Controls (`maxWidth: 540`, `padding(.horizontal, 14).padding(.bottom, 8)`):**
     * **Primary CTA Button (`minHeight: 60pt`, capsule, `themePrimary`):** `ic_kid_listen` + `"Listen again"` (if `card.completed`) or `"Listen to the story"` (`titleMedium`, `.bold`).
     * **Pager Navigation Row (`padding(.top, 6)`):**
       * `TonalIconButton(icon: "ic_kid_back", label: "Previous hero")` — disabled when `currentPage == 0`. Animates `withAnimation { currentPage -= 1 }`.
       * Center indicator stack (`spacing: 4`):
         * 7 dots (`HStack(spacing: 6)`): `11pt` circle in `themePrimary` if active, `7pt` circle in `themeOutline` if inactive.
         * `"Hero \(currentPage + 1) of \(cards.count)"` (`labelLarge`).
       * `TonalIconButton(icon: "ic_kid_next", label: "Next hero")` — disabled when `currentPage == cards.count - 1`. Animates `withAnimation { currentPage += 1 }`.

### Screen 2: Story Player (`StoryPlayerView` + `StoryPlayerViewModel`)

* **ViewModel (`StoryPlayerViewModel`):**
  * Initialized with `heroId` and `HeroRepository`.
  * Loads `hero = repository.hero(byId: heroId)` and snapshots `language`, `captionsEnabled`, and `narrationEnabled`.
  * If `hero == nil`: sets `notFound = true` (displays `🤔`, `"We could not find that hero."`, `KidOutlinedButton("Go Back")`).
  * Otherwise calls `repository.markSeen(hero.id)`.
  * Exposes `onPageChanged(_:)`, `toggleLanguage()`, `toggleCaptions()`, `toggleNarration()`, and `completeStory()` (sets `finished = true` and calls `repository.markCompleted(hero.id)`).
* **Layout Hierarchy (`ZStack` on `themeBackground`):**
  1. **Top Bar (`padding(.horizontal, 4)`):**
     * Back button (`48 × 48pt`, `ic_kid_back`, `"Back to heroes"`).
     * `hero.name` (`titleLarge`, `.black`, `themePrimary`, `.accessibilityAddTraits(.isHeader)`).
     * Language toggle button (`minHeight: 48pt`): text `"PAT"` or `"EN"` (`.bold`); accessibility label `"Switch to English"` / `"Switch to Jamaican Patois"`, accessibility value `"Jamaican Patois"` / `"English"`.
     * Captions toggle button (`48 × 48pt`): `ic_kid_captions` / `ic_kid_captions_off`; accessibility label `"Captions"`, `.isSelected` trait when enabled.
  2. **Story Pager (`TabView(selection: $currentPage)` with `.tabViewStyle(.page(indexDisplayMode: .never))`):**
     * Each scene renders `PortraitSpreadView(hero: hero, detailReserve: captionsEnabled ? 132 : 38)`:
       * `"Page \(scene.page) of \(hero.scenes.count)"` (`labelLarge`, `themePrimary`).
       * If `captionsEnabled`: rounded surface (`maxWidth: 540`, `cornerRadius: 16`, `themeSurfaceVariant`) containing `hero.caption(for: scene, language: language)` (`bodyLarge`, `themeOnSurfaceVariant`, padding `14pt` H / `10pt` V).
  3. **Bottom Controls (`padding(top: 4, leading: 8, trailing: 8, bottom: 8)`):**
     * `TonalIconButton("ic_kid_back", label: "Previous page")` — disabled at `page == 0`.
     * `TonalIconButton("ic_kid_replay", label: "Replay narration")` — always calls `narrator.speak(...)` for the current page & language (even if auto-narration is muted).
     * Auto-narration toggle (`48 × 48pt`): `ic_kid_listen` / `ic_kid_mute`, accessibility label `"Auto narration"`.
     * Primary `Button` (`minHeight: 56pt`, capsule, `themePrimary`): `"Earn badge!"` on last page (`isLastPage`), `"Next page"` otherwise.
       * On tap: calls `narrator.stop()`. If `isLastPage`, calls `viewModel.completeStory()` and sets `badgeVisible = true` with fade + scale animation; else animates `currentPage += 1`.
  4. **Narration Synchronization:**
     * `.task(id: NarrationKey(heroId: hero.id, page: currentPage, language: language, enabled: narrationEnabled))`: stops current speech and if `narrationEnabled`, calls `narrator.speak(text: ..., language: ...)`.
     * `narrator.onFinished`: if `currentPage < hero.scenes.count - 1`, animates `currentPage += 1`. **Never** auto-opens the badge overlay on the last page (exact Android parity).
* **`BadgeEarnedOverlay` (when `badgeVisible == true`):**
  * Full-screen scrim `#0E1A12` @ 90% opacity + `ConfettiOverlayView(seed: deterministicHash(hero.id), pieceCount: 70)`.
  * Transition: `.opacity.combined(with: .scale(scale: reduceMotion ? 1.0 : 0.7))`.
  * Centered parchment card (`#FFF8E7`, `cornerRadius: 32`, outer padding `32pt`, inner padding `28pt`, wrapped in `ScrollView` with `.scrollBounceBehavior(.basedOnSize)` so small devices / AX Dynamic Type never clip buttons):
    * `"YOU DID IT!"` (`headlineLarge`, `.black`, `#1B7A3D`)
    * `hero.badgeSymbol` (`88pt`)
    * `hero.badgeName` (`headlineMedium`, `.heavy`, `#14110F`, centered)
    * `hero.keyMessage` (`bodyLarge`, `#4A4238`, centered)
    * `BigKidButton(text: "See My Badges", emoji: "🏅")` $\rightarrow$ dismisses overlay & calls `router.openRewardsReplacingStory()`
    * `KidOutlinedButton(text: "Read Again")` $\rightarrow$ dismisses overlay (stays on story)

### Screen 3: My Badges (`RewardsView` + `RewardsViewModel`)

* **Auto-Switch Rule:** If `viewModel.paradeUnlocked` (`progress.allComplete`) is `true`, render `ParadeView(onBack: router.pop)` immediately (matching `RewardsScreen.kt` line 64).
* **Layout Hierarchy (`VStack` on `themeBackground`):**
  1. **Top Bar (`padding(top: 16, leading: 8, trailing: 16)`):**
     * Circular `52 × 52pt` back button (`"←"`, `26pt`, `.bold`, `themeSurfaceVariant` fill, `accessibilityLabel("Back")`).
     * `VStack(alignment: .leading)`: `"My Badges"` (`headlineMedium`, `.black`) + `"\(completedCount) of \(totalCount) earned"` (`bodyMedium`, `themeOnSurfaceVariant`).
  2. **`ScrollView` + `LazyVStack(spacing: 12)` (`padding(.horizontal, 20).padding(.bottom, 28)`):**
     * 7 `BadgeRow` cards (`cornerRadius: 22`, fill: `earned ? themeSurface : themeSurfaceVariant`, shadow radius `earned ? 4 : 1`):
       * `64 × 64pt` circle (`earned ? heroGold.opacity(0.35) : themeSurface`) showing `hero.badgeSymbol` or `"🔒"` (`30pt`).
       * `VStack(alignment: .leading)`: `earned ? hero.badgeName : "Mystery Badge"` (`titleMedium`, `.bold`) + `hero.name` (`bodyMedium`, `themeOnSurfaceVariant`).
       * Trailing: `"✅"` (`24pt`) if `earned`, else `KidOutlinedButton(text: "Play", emoji: "▶️")` calling `router.openHeroFromRewards(hero.id)`.
       * Accessibility: Combine non-button labels into `"\(hero.name): \(earned ? "badge earned" : "badge not yet earned")"` while keeping the `"Play"` button independently focusable by VoiceOver.
     * Footer prompt card (`cornerRadius: 24`, `themeSurfaceVariant`, `20pt` padding):
       * `BigEmojiView("🎉", size: 56)`
       * `"Collect all 7 badges to unlock the National Heroes Day Parade!"` (`titleMedium`, centered)
       * `"\(7 - completedCount) to go"` (`bodyLarge`, `.bold`, `heroGreen`).

### Screen 4: National Heroes Day Parade (`ParadeView`)

* **Background:** Full-bleed `LinearGradient` top-to-bottom (`#1B7A3D` $\rightarrow$ `#0E4A24` $\rightarrow$ `#14110F`) ignoring safe area, overlaid with `ConfettiOverlayView(seed: 1962, pieceCount: 110)`.
* **Content (`ScrollView` centered vertically with `ViewThatFits`/flexible frame, `24pt` padding):**
  * `"🇯🇲"` (`72pt`)
  * `"Happy National Heroes Day!"` (`headlineLarge`, `.black`, `heroGold`, centered)
  * `"You met all seven heroes of Jamaica!"` (`titleLarge`, `.white`, centered)
  * `"🪶  ⭐  👑  ⚖️  🕊️  📜  🔧"` (`34pt`, centered)
  * `"Nanny • Sharpe • Garvey • Gordon • Bogle • Manley • Bustamante"` (`bodyLarge`, `.white.opacity(0.92)`, centered)
  * `BigKidButton(text: "Back to Heroes", emoji: "🏅", container: heroGold, contentColor: heroBlack)` calling `router.pop()`.

### Screen 5: Grown-Up Settings (`SettingsView` + `SettingsViewModel`)

* **Layout Hierarchy (`VStack` on `themeBackground`):**
  1. **Top Bar (`padding(top: 16, leading: 8, trailing: 16)`):**
     * Circular `52 × 52pt` back button (`"←"`, `26pt`, `.bold`, `themeSurfaceVariant`, `accessibilityLabel("Back")`).
     * `"Grown-Up Settings"` (`headlineMedium`, `.black`).
  2. **`ScrollView` (`padding(20)`, `VStack(spacing: 16)`):**
     * **Language Section (`SectionHeaderView(emoji: "🗣️", title: "Story language")`):**
       * Card (`cornerRadius: 20`, `themeSurface`, `16pt` padding):
         * `"English"` button (`cornerRadius: 16`, `heroGreen` when selected else `themeSurfaceVariant`, `"✅"` or `"⭕"`, white vs `themeOnSurfaceVariant` text, accessibility `isSelected`).
         * `"Jamaican Patois"` button (same styling).
     * **Sound Section (`SectionHeaderView(emoji: "🔊", title: "Sound")`):**
       * Card (`cornerRadius: 20`, `themeSurface`, `8pt` padding) with 3 `Toggle` rows (`tint(heroGreen)`):
         * `"Narration"` / `"Read stories aloud"`
         * `"Words on screen"` / `"Show read-along captions"`
         * `"Sound effects"` / `"Celebration sounds"` *(persisted in `UserDefaultsProgressStore` for 1:1 Android parity; SFX audio clips are deferred to a future milestone, matching Android)*
     * **Progress Section (`SectionHeaderView(emoji: "🏅", title: "Progress")`):**
       * Card (`cornerRadius: 20`, `themeSurface`, `16pt` padding):
         * `"\(completedCount) of \(totalCount) hero stories completed"` (`bodyLarge`).
         * `KidOutlinedButton(text: "Start Over", emoji: "🔄")` opening `.alert("Start over?")`.
     * **About Section (`SectionHeaderView(emoji: "ℹ️", title: "About")`):**
       * Card (`cornerRadius: 20`, `themeSurface`, `16pt` padding):
         * `"Heroes of Jamaica teaches children ages 4-6 about the seven National Heroes and Heroine of Jamaica."` (`bodyMedium`, `themeOnSurfaceVariant`)
         * `"No ads. No tracking. No internet needed. All progress stays on this device."` (`bodyMedium`, `.bold`, `heroGreen`)
* **Reset Confirmation Alert:**
  * Title: `"Start over?"`
  * Message: `"This will clear every badge your child has earned."`
  * Destructive button: `"Yes, clear"` $\rightarrow$ `viewModel.resetProgress()`
  * Cancel button: `"Keep badges"`

---

## 9. Accessibility & Kid-Usability

* **Touch Targets:** Every interactive control meets or exceeds Android's kid-sized dimensions (`48 × 48pt` minimum for header icon buttons, `52 × 52pt` for pager controls, `56–64pt` height for primary action pills), well above Apple's `44 × 44pt` HIG minimum.
* **VoiceOver Parity:**
  * Screen headers (`Heroes of Jamaica`, hero title on carousel, `hero.name` in StoryPlayer) marked with `.accessibilityAddTraits(.isHeader)`.
  * Badges header button announces `"My badges"` + value `"\(completedCount) of 7 badges earned"`.
  * Language toggle announces action (`"Switch to English"` / `"Switch to Jamaican Patois"`) and state value (`"English"` / `"Jamaican Patois"`).
  * Portrait `Image` carries the localized JIS description while the visual credit label is `.accessibilityHidden(true)` so VoiceOver doesn't repeat the attribution.
  * `BadgeRow` keeps the `"Play"` button as a separate accessibility element rather than swallowing it inside the row summary.
* **Dynamic Type & Small Screens:** All detail columns inside `PortraitSpreadView`, `BadgeEarnedOverlay`, `ParadeView`, `RewardsView`, and `SettingsView` sit inside `ScrollView`s so Accessibility XL–XXXL text sizes never clip off-screen.
* **Reduce Motion:** `ConfettiOverlayView` pauses animation when `@Environment(\.accessibilityReduceMotion)` is `true`, and `BadgeEarnedOverlay` switches from scale+fade to opacity-only fade.

---

## 10. Known iOS Port Pitfalls & Edge Cases

| # | Pitfall / Edge Case | Impact | Mitigation |
| --- | --- | --- | --- |
| 1 | `AVSpeechUtteranceDefaultSpeechRate` is `0.5` (not `1.0`) | Setting `rate = 0.90` makes TTS twice as fast as Android | Multiply `AVSpeechUtteranceDefaultSpeechRate * 0.90` (EN) / `0.92` (PAT) |
| 2 | Hardware Silent Switch mutes `AVSpeechSynthesizer` | Default audio session silences stories when mute toggle is on | Configure `AVAudioSession` with `.playback` + `.spokenAudio` |
| 3 | Stale `didFinish` after manual `stop()` or page turn | Causes unwanted auto-advance on the new page | Track `activeUtterance` identity; ignore `didCancel` and mismatched utterances |
| 4 | `UserDefaults.bool(forKey:)` returns `false` if unset | Narration, captions, and SFX would default to OFF on fresh install | Use `object(forKey:) as? Bool ?? true` or `register(defaults:)` |
| 5 | Swift `String.hashValue` is randomized per process launch | Confetti seed `hero.id.hashValue` differs on every run | Use deterministic 32-bit FNV-1a string hash + seeded PRNG |
| 6 | `TabView(.page)` vs interactive swipe-back gesture | Swiping left from page 0 can accidentally pop screen | Hide system nav bar & rely on explicit `48–52pt` Back buttons |
| 7 | iPhone SE (375×667) & landscape clipping | `BadgeEarnedOverlay` or `ParadeView` could clip vertically | Wrap modal card & parade body in `ScrollView` with `.scrollBounceBehavior(.basedOnSize)` |
| 8 | iPad Split View / Slide Over window resizing | Fixed device idioms (`UIDevice.userInterfaceIdiom`) break in Split View | Use `GeometryReader` bounds (`width >= 540 && width > height * 1.35`) just like Android `BoxWithConstraints` |
| 9 | Missing `PrivacyInfo.xcprivacy` for `UserDefaults` | App Store Connect rejects build (ITMS-91053) | Include `PrivacyInfo.xcprivacy` declaring `NSPrivacyAccessedAPICategoryUserDefaults` reason `CA92.1` |
| 10 | App Store Kids Category restrictions | External URLs or tracking SDKs fail Kids Review | Zero external links, zero network calls, zero third-party SDKs, `4+` age rating |

---

## 11. Phased Implementation Roadmap & Milestones

| Phase | Deliverables | Dependencies | Exit Criteria |
| --- | --- | --- | --- |
| **Phase 1: Scaffold & Assets** | `ios/project.yml`, `JamaicaHeroes.xcodeproj`, `HeroesCore` SPM package, `Assets.xcassets` (colors, 7 JPEGs, 9 SVGs, `AppIcon`), `Localizable.xcstrings` | None | `xcodebuild` builds empty app shell cleanly; all assets resolve in Asset Catalog |
| **Phase 2: `HeroesCore` & Tests** | `Hero.swift`, `Progress.swift`, `HeroesRoster.swift` (verbatim copy), `ProgressStore.swift`, `HeroRepository.swift`, `HeroesCoreTests` | Phase 1 | `swift test` passes 100% (16 ported core tests + `UserDefaultsProgressStoreTests`) |
| **Phase 3: Design System & Shared UI** | `HeroTheme.swift`, `HeroPortraitView.swift`, `HeroArtworkView.swift`, `PortraitSpreadView.swift`, `Components.swift`, `ConfettiOverlayView.swift` | Phase 1–2 | Xcode Previews render all 7 portraits, 12 backdrops, Light/Dark modes, and stacked/split orientations cleanly |
| **Phase 4: `Narrator` Engine** | `StoryNarrating`, `AVSpeechSynthesizerNarrator`, `AVAudioSession` setup, interruption handling, `NarratorTests` | Phase 2 | TTS speaks EN & PAT (`en-JM` fallback `en-US`) with silent switch ON; `didCancel` never triggers `onFinished` |
| **Phase 5: Navigation & 5 Feature Screens** | `AppContainer`, `AppRouter`, `HeroListView/VM`, `StoryPlayerView/VM` + `BadgeEarnedOverlay`, `RewardsView/VM` + `ParadeView`, `SettingsView/VM` | Phase 3–4 | Full interactive user journey works end-to-end on iPhone & iPad simulators |
| **Phase 6: Accessibility & E2E Testing** | VoiceOver audit, Dynamic Type AX3 checks, Reduce Motion checks, `JamaicaHeroesTests`, `JamaicaHeroesUITests` (porting `.verify/*.ps1`) | Phase 5 | `xcodebuild test` passes all unit & XCUITests across iPhone SE, iPhone 16, and iPad Air |
| **Phase 7: Release & Compliance** | `PrivacyInfo.xcprivacy`, App Store Kids Category checklist, Archive & TestFlight validation | Phase 6 | Release archive passes `xcodebuild archive` and App Store Connect validation with zero warnings |

---

## 12. Comprehensive Testing & Verification Strategy

### Unit Test Matrix

1. **`HeroesRosterTest.swift` (10 tests ported 1:1 from `HeroesRosterTest.kt`):**
   * Roster contains exactly 7 heroes (`count == 7`, `all.count == 7`).
   * Hero IDs are unique.
   * Every hero has 4 scenes numbered `1, 2, 3, 4`.
   * Every scene has non-blank English caption, Patois caption, and symbol.
   * `nanny` is the only heroine.
   * Roster titles match the 7 JIS hero profiles verbatim.
   * Both English and Patois captions retain the 7 documented historical anchor terms (`"Windward Maroons"`, `"1831"`, `"1914"`, `"House of Assembly"`, `"1865"`, `"1938"`, `"1962"`).
   * `hero(byId:)` finds `"bogle"` (`"Paul Bogle"`) and returns `nil` for `"napoleon"`.
   * `narration(in:)` joins all 4 scene captions in order.
   * Patois narration differs from English narration.
2. **`ProgressTest.swift` (6 tests ported 1:1 from `ProgressTest.kt`):**
   * Fresh progress reports `0%`, `0` completed, `allComplete == false`, `isCompleted == false`, `isSeen == false`.
   * `markingSeen` does not award a badge.
   * `markingCompleted` awards a badge and marks seen.
   * `percent` rounds down (`1/7 == 14`, `3/7 == 42`).
   * Completing all 7 unlocks `allComplete == true` and `100%`.
   * Unknown hero IDs (`"napoleon"`) never inflate `completedCount`.
3. **iOS-Specific Unit Tests:**
   * `UserDefaultsProgressStoreTests`: fresh-install defaults (`captions == true`, `narration == true`, `sfx == true`, `language == .english`), persistence across separate store instances sharing the same suite, and `resetProgress()` preserving language/audio toggles.
   * `StoryPlayerViewModelTests`: `notFound` handling, `markSeen` on load, page clamping, `completeStory()` idempotency.
   * `RewardsViewModelTests` & `SettingsViewModelTests`: state reflection and reset propagation.
   * `NarratorTests`: `rate` calibration (`< 0.5`), `activeUtterance` filtering on `didCancel` vs `didFinish`.

### E2E UI Test Matrix (`JamaicaHeroesUITests`)

* **Port of `.verify/collect-badges.ps1`:** Open `My Badges`, iterate through all 7 heroes via `"Play"` $\rightarrow$ `"Next page"` ×3 $\rightarrow$ `"Earn badge!"` $\rightarrow$ `"See My Badges"`, assert `"Happy National Heroes Day!"` appears automatically after the 7th badge.
* **Port of `.verify/settings-patois.ps1`:** Open `Settings`, select `"Jamaican Patois"`, return to carousel, open a story, and verify Patois caption text renders.
* **Port of `.verify/reset-check.ps1`:** Open `Settings` $\rightarrow$ `"Start Over"` $\rightarrow$ `"Yes, clear"` $\rightarrow$ verify `"0 of 7 hero stories completed"` and `"0 of 7 earned"` in `My Badges`, while language selection remains intact.
* **Persistence across app restart:** Earn a badge, terminate `XCUIApplication`, relaunch, and verify `"Listen again"` and `"1 of 7 badges earned"` persist.

### Device, Orientation & Accessibility Verification Matrix

* **iPhone SE (3rd gen, 375×667):** Verify `PortraitSpreadView` keeps portrait visible above captions without clipping `BadgeEarnedOverlay`.
* **iPhone 16 / 16 Pro (Portrait & Landscape):** Verify `PortraitSpreadView` transitions to side-by-side split layout in landscape (`width >= 540 && width > height * 1.35`).
* **iPhone 16 Pro Max:** Verify `maxWidth: 540` constraints keep buttons and captions well-proportioned.
* **iPad Air / iPad Pro 13" (Portrait, Landscape, Split View):** Verify adaptive layout across full-screen and 1/2 / 1/3 Split View widths.
* **Modes:** Light Mode, Dark Mode, VoiceOver navigation, Dynamic Type (`AX3`), Reduce Motion ON, and Physical Device Hardware Silent Switch ON.

### CLI Build & Test Commands

```bash
# 1. Run pure Swift core tests (fast, headless)
cd ios/Packages/HeroesCore && swift test

# 2. Build and run full app + UI test suite on iOS Simulator
xcodebuild test \
  -project ios/JamaicaHeroes.xcodeproj \
  -scheme JamaicaHeroes \
  -destination 'platform=iOS Simulator,name=iPhone 16'

# 3. Build Release Archive for App Store / TestFlight validation
xcodebuild archive \
  -project ios/JamaicaHeroes.xcodeproj \
  -scheme JamaicaHeroes \
  -archivePath ios/build/JamaicaHeroes.xcarchive
```

---

## 13. App Store Release & Compliance Checklist

* **`PrivacyInfo.xcprivacy` (Required by Apple):**
  * `NSPrivacyTracking`: `false`
  * `NSPrivacyTrackingDomains`: `[]`
  * `NSPrivacyCollectedDataTypes`: `[]`
  * `NSPrivacyAccessedAPITypes`:
    * `NSPrivacyAccessedAPIType`: `NSPrivacyAccessedAPICategoryUserDefaults`
    * `NSPrivacyAccessedAPITypeReasons`: `["CA92.1"]`
* **App Store Connect Kids Category (Ages 5 & Under):**
  * Age Rating: `4+` (Made for Kids — Ages 5 & Under).
  * No external outbound web links, no IAP, no ads, no third-party analytics or crash reporters.
  * Privacy Policy URL (required on App Store Connect listing): host a static page stating *"No ads. No tracking. No internet needed. All progress stays on this device."*
* **Content & Image Provenance (per `docs/content-sources.md` & `README.md`):**
  * Retain on-screen JIS portrait credits (`Source: Jamaica Information Service` / `Historical likeness · Jamaica Information Service`) and VoiceOver descriptions.
  * Do not introduce award years (Nanny & Sharpe gazette dates omitted per `docs/content-sources.md`).
  * Prior to public App Store release, complete a review of the English and Jamaican Patois captions and pronunciation by a Jamaican early-childhood educator and a Jamaican Patois reviewer.

---

## 14. Future Roadmap Parity (Out of Scope for Initial 1:1 Port)

To keep Android and iOS feature-aligned, the following items from Android's `README.md` (*Not yet done*) are explicitly **out of scope** for the initial 1:1 port and deferred to subsequent releases:

1. **Recorded English + Patois Narration:** Replace `AVSpeechSynthesizerNarrator` with an `AVAudioPlayer`-backed implementation behind the `StoryNarrating` protocol (plus a scrubbable "listen again" control).
2. **Commissioned Illustrations:** Replace procedural `HeroArtworkView` backdrops with custom artwork while retaining JIS portrait attribution where applicable.
3. **Celebration Sound Effects:** Wire bundled chime/fanfare clips to the already-persisted `soundEffectsEnabled` setting.
4. **Educator & Patois Review:** Final copy/pronunciation sign-off prior to public App Store launch.
