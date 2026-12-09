# Graph Report - JamaicaHeroes  (2026-12-08)

## Corpus Check
- 40 files · ~14,319 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 38 file(s) not represented in the graph (top: .xml 28, .pro 3, .properties 2)
- WARNING: 38 of 85 files seen (45%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 408 nodes · 861 edges · 26 communities (7 shown, 19 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 12 edges (avg confidence: 0.88)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Components.kt
- HeroesNavHost.kt
- HeroesRosterTest
- Narrator
- Progress
- HeroArtwork.kt
- ProgressDataStore
- PortraitSpread.kt
- Hero
- HeroesNavHost.kt
- Portrait
- JamaicaHeroesApp.kt

## God Nodes (most connected - your core abstractions)
1. `Hero` - 25 edges
2. `HeroRepository` - 24 edges
3. `Progress` - 19 edges
4. `ProgressDataStore` - 19 edges
5. `StoryLanguage` - 18 edges
6. `Backdrop` - 17 edges
7. `StoryPlayerViewModel` - 14 edges
8. `StoryPlayerScreen()` - 12 edges
9. `SettingsViewModel` - 12 edges
10. `HeroesRosterTest` - 11 edges

## Surprising Connections (you probably didn't know these)
- `Architecture` --references--> `ProgressDataStore`  [INFERRED]
  README.md → core/src/main/java/com/jamaica/heroes/core/data/ProgressDataStore.kt
- `Design decisions worth knowing` --references--> `Narrator`  [INFERRED]
  README.md → shared/src/main/java/com/jamaica/heroes/shared/audio/Narrator.kt
- `HeroArtwork()` --references--> `HeroScene`  [EXTRACTED]
  shared/src/main/java/com/jamaica/heroes/shared/artwork/HeroArtwork.kt → core/src/main/java/com/jamaica/heroes/core/model/Hero.kt
- `SceneThumb()` --references--> `HeroScene`  [EXTRACTED]
  shared/src/main/java/com/jamaica/heroes/shared/artwork/HeroArtwork.kt → core/src/main/java/com/jamaica/heroes/core/model/Hero.kt
- `HeroName()` --references--> `Hero`  [EXTRACTED]
  feature/hero_list/src/main/java/com/jamaica/heroes/feature/hero_list/HeroListScreen.kt → core/src/main/java/com/jamaica/heroes/core/model/Hero.kt

## Import Cycles
- None detected.

## Communities (26 total, 19 thin omitted)

### Community 1 - "Components.kt"
Cohesion: 0.14
Nodes (16): BadgeRow(), ParadeScreen(), RewardsRoute(), RewardsScreen(), BadgeEarnedOverlay(), snapshotFlowPage(), StoryPlayerRoute(), StoryPlayerScreen() (+8 more)

### Community 4 - "Narrator"
Cohesion: 0.10
Nodes (16): Dates and portraits, Historical sources for the stories, Story by story, Architecture, Build & run, Design decisions worth knowing, Heroes of Jamaica, Not yet done (next steps) (+8 more)

### Community 6 - "HeroArtwork.kt"
Cohesion: 0.08
Nodes (21): Backdrop, BLUE_MOUNTAINS, CHURCH, COURTROOM, HARBOUR, JUNGLE, PARADE, PLANTATION (+13 more)

### Community 7 - "ProgressDataStore"
Cohesion: 0.08
Nodes (3): ProgressDataStore, Keys, CoreModule

### Community 9 - "Hero"
Cohesion: 0.06
Nodes (17): HeroRepository, HeroesRoster, Hero, HeroScene, StoryLanguage, ENGLISH, PATOIS, HeroCardUiState (+9 more)

### Community 10 - "HeroesNavHost.kt"
Cohesion: 0.14
Nodes (9): HeroesNavHost(), Routes, HeroListRoute(), HeroListScreen(), HeroName(), LanguageOption(), SettingsRoute(), SettingsScreen() (+1 more)

### Community 14 - "Portrait"
Cohesion: 0.22
Nodes (8): Portrait, BOGLE, BUSTAMANTE, GARVEY, GORDON, MANLEY, NANNY, SHARPE

## Knowledge Gaps
- **23 isolated node(s):** `BLUE_MOUNTAINS`, `JUNGLE`, `VILLAGE`, `SEA`, `PLANTATION` (+18 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 133 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **19 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Hero` connect `Hero` to `StoryPlayerScreen.kt`, `Components.kt`, `HeroesRosterTest`, `PortraitSpread.kt`, `HeroesNavHost.kt`?**
  _High betweenness centrality (0.224) - this node is a cross-community bridge._
- **Are the 6 inferred relationships involving `Progress` (e.g. with `.`completing all seven unlocks the parade`()` and `.`fresh progress reports zero percent and no badges`()`) actually correct?**
  _`Progress` has 6 INFERRED edges - model-reasoned connections that need verification._
- **What connects `BLUE_MOUNTAINS`, `JUNGLE`, `VILLAGE` to the rest of the system?**
  _23 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `StoryPlayerScreen.kt` be split into smaller, more focused modules?**
  _Cohesion score 0.05543071161048689 - nodes in this community are weakly interconnected._
- **Why does `StoryLanguage` connect `Hero` to `StoryPlayerScreen.kt`, `ProgressDataStore`?**
  _High betweenness centrality (0.140) - this node is a cross-community bridge._
- **Should `Components.kt` be split into smaller, more focused modules?**
  _Cohesion score 0.14153846153846153 - nodes in this community are weakly interconnected._
- **Why does `HeroRepository` connect `Hero` to `Progress`, `ProgressDataStore`?**
  _High betweenness centrality (0.114) - this node is a cross-community bridge._