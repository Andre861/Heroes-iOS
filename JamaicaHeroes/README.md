# Heroes of Jamaica

An offline-first Android app that teaches children ages 4–6 about the
**seven National Heroes and Heroine of Jamaica**.

Built with Kotlin, Jetpack Compose (Material 3), Hilt, DataStore and Navigation.
No ads, no tracking, no network calls, no bundled audio blobs.

---

## The heroes taught

| # | Hero / Heroine | Badge earned |
|---|----------------|--------------|
| 1 | Nanny of the Maroons *(Heroine)* | 🪶 Freedom Feather |
| 2 | Samuel Sharpe | ⭐ Justice Star |
| 3 | Marcus Mosiah Garvey | 👑 Dream Crown |
| 4 | George William Gordon | ⚖️ Kind Heart Medal |
| 5 | Paul Bogle | 🕊️ Freedom Bell |
| 6 | Norman Washington Manley | 📜 Nation Builder Scroll |
| 7 | Sir Alexander Bustamante | 🔧 Labour Wrench |

The [roster and story copy](core/src/main/java/com/jamaica/heroes/core/HeroesRoster.kt)
include four short pages per hero, in English and Jamaican Patois. See the
[historical source notes](docs/content-sources.md) for a story-by-story fact check,
image provenance, and why the app does not teach award years.

---

## Screens

1. **Hero list** — swipeable, portrait-first carousel with large story and navigation buttons.
2. **Story player** — large JIS portraits, four pages per hero, narration, read-along captions,
   EN/PAT toggle, replay, mute, page indicators, badge reward overlay.
3. **My Badges** — 7 badge slots, locked/unlocked states, progress prompt.
4. **National Heroes Day Parade** — unlocks automatically at 7/7 with confetti.
5. **Grown-Up Settings** — story language, narration / captions / SFX toggles,
   progress reset, privacy statement.

---

## Architecture

```
JamaicaHeroes/
├── app/                     Application, MainActivity, NavHost, theme wiring
├── core/                    Hero model, HeroesRoster, Progress, HeroRepository,
│                            ProgressDataStore (DataStore), Hilt CoreModule
├── shared/                  Material 3 theme, procedural artwork engine,
│                            Narrator (TTS), reusable kid-sized components
└── feature/
    ├── hero_list/           Carousel screen + ViewModel
    ├── story_player/        Scene pager + narration + badge flow
    ├── rewards/             Badge gallery + Parade finale
    └── settings/            Language, audio, reset
```

* **MVVM + unidirectional data flow** — ViewModels expose `StateFlow<UiState>`,
  screens are stateless and collect with `collectAsStateWithLifecycle()`.
* **Single source of truth** — `ProgressDataStore` (Jetpack DataStore).
  Progress survives process death and app restarts.
* **DI** — Hilt (`@HiltAndroidApp`, `@HiltViewModel`, `@InstallIn(SingletonComponent)`).
* **Min SDK 24 / target SDK 35**, Java 17, Compose BOM 2025.04.01, Kotlin 2.1.20.

---

## Build & run

Requirements: JDK 17, Android SDK with platform 35 + build-tools 35.

```powershell
cd JamaicaHeroes
$env:JAVA_HOME="C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot"
.\gradlew.bat :app:assembleDebug
```

APK output: `app/build/outputs/apk/debug/app-debug.apk`
(Debug builds install as `com.jamaica.heroes.debug`.)

Install on a device:

```powershell
adb install -r app\build\outputs\apk\debug\app-debug.apk
adb shell am start -n com.jamaica.heroes.debug/com.jamaica.heroes.MainActivity
```

Unit tests (16 tests covering roster integrity and progress maths):

```powershell
.\gradlew.bat :core:testDebugUnitTest
```

---

## Design decisions worth knowing

**Narration uses on-device text-to-speech, not bundled MP3s.**
The approved plan called for recorded English + Patois narration
(`app/src/main/res/raw/*.mp3`, ~30 MB). Those recordings do not exist yet, so
the `Narrator` class in `shared/audio/Narrator.kt` reads each page with the
device's offline TTS engine, requesting a Jamaican English voice (`en-JM`) when
the engine offers one and falling back to generic English otherwise. If a device
has no usable voice the app degrades silently and the read-along captions carry
the story. To swap in real recordings later, replace `Narrator` with a Media3
`ExoPlayer` wrapper — the story player only calls `speak()` / `stop()` /
`onFinished`, so nothing else has to change.

**Hero portraits come from the Jamaica Information Service (JIS).**
The hero carousel and every story page show the portrait used on the
[JIS National Heroes roster](https://jis.gov.jm/information/heroes/), with an
on-screen credit and a TalkBack description. Nanny, Sharpe and Bogle are
labelled as historical likenesses. The original JPEGs are bundled in
`shared/src/main/res/drawable-nodpi/` and never downloaded by the app.

| Hero | Original JIS file |
| --- | --- |
| Nanny of the Maroons | [nanny.jpg](https://jis.gov.jm/media/nanny.jpg) |
| Samuel Sharpe | [samsharpe.jpg](https://jis.gov.jm/media/samsharpe.jpg) |
| Marcus Mosiah Garvey | [marcusgarvey1.jpg](https://jis.gov.jm/media/marcusgarvey1.jpg) |
| George William Gordon | [georgegordon.jpg](https://jis.gov.jm/media/georgegordon.jpg) |
| Paul Bogle | [paulbogle.jpg](https://jis.gov.jm/media/paulbogle.jpg) |
| Norman Washington Manley | [michealmanley.jpg](https://jis.gov.jm/media/michealmanley.jpg) (the file used on [his JIS profile](https://jis.gov.jm/information/heroes/norman-washington-manley/)) |
| Sir Alexander Bustamante | [abustamante.jpg](https://jis.gov.jm/media/abustamante.jpg) |

The uncropped portrait stays visible on every page. On phones it appears above
the captions; in a wide, short window, the app can place the image and text side
by side. Every hero has four pages in both languages, a badge and a key message.

---

## Verification performed

| Check | Result |
|-------|--------|
| `:app:assembleDebug testDebugUnitTest` | Build successful; 16 unit tests, 0 failures |
| Samsung SM-A366E install and cold launch via wireless ADB | Successful |
| Portrait size on the Samsung | 1,000 × 1,016 px on the carousel and story, 93% of the screen width |
| Story navigation, captions, and badge overlay | Smoke-tested on Android |

Earlier end-to-end badge, language, and reset walkthrough scripts are in `.verify/`
(`collect-badges.ps1`, `settings-patois.ps1`, `reset-check.ps1`).

---

## Not yet done (next steps)

* Replace procedural artwork with commissioned illustrations.
* Replace TTS with recorded English + Patois narration (and a "listen again"
  turntable that scrubs within a page).
* Wider device and accessibility testing, including more tablets and landscape sizes.
* Instrumented Compose UI tests (`connectedAndroidTest`).
* Play Console listing, content rating (kids), and signed release AAB.
* Before public release, request a review of the [source-checked content](docs/content-sources.md)
  by a Jamaican early-childhood educator and a Jamaican Patois reviewer.
