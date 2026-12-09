import Foundation

/// Background scenery type rendered procedurally by the shared artwork engine.
/// Keeping this an enum (instead of bitmap assets) means the app ships tiny,
/// scales to any screen, and needs no network.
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

/// Language for narration + captions.
public enum StoryLanguage: String, CaseIterable, Sendable {
    case english = "ENGLISH"
    case patois = "PATOIS"
}

/// One illustrated page of a hero's story.
public struct HeroScene: Hashable, Sendable {
    /// 1-based page number.
    public let page: Int
    /// Read-along caption in English.
    public let captionEng: String
    /// Read-along caption in Jamaican Patois.
    public let captionPat: String
    /// Large friendly glyph shown on the page (pre-reader anchor).
    public let symbol: String
    /// Scenery drawn behind the glyph.
    public let backdrop: Backdrop

    public init(page: Int, captionEng: String, captionPat: String, symbol: String, backdrop: Backdrop) {
        self.page = page
        self.captionEng = captionEng
        self.captionPat = captionPat
        self.symbol = symbol
        self.backdrop = backdrop
    }
}

/// A Jamaican National Hero or National Heroine.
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

    public init(
        id: String,
        name: String,
        title: String,
        heroine: Bool,
        keyMessage: String,
        badgeSymbol: String,
        badgeName: String,
        accentARGB: UInt32,
        scenes: [HeroScene]
    ) {
        self.id = id
        self.name = name
        self.title = title
        self.heroine = heroine
        self.keyMessage = keyMessage
        self.badgeSymbol = badgeSymbol
        self.badgeName = badgeName
        self.accentARGB = accentARGB
        self.scenes = scenes
    }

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
