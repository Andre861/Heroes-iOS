import SwiftUI
import UIKit

// Jamaica flag inspired palette — 1:1 parity with JamaicaHeroesTheme.kt.

public extension Color {
    static let heroGreen = Color(red: 0x1B / 255, green: 0x7A / 255, blue: 0x3D / 255)
    static let heroGreenDark = Color(red: 0x0E / 255, green: 0x4A / 255, blue: 0x24 / 255)
    static let heroGold = Color(red: 0xF2 / 255, green: 0xB7 / 255, blue: 0x05 / 255)
    static let heroBlack = Color(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255)
    static let heroParchment = Color(red: 0xFF / 255, green: 0xF8 / 255, blue: 0xE7 / 255)
    static let heroRed = Color(red: 0xC0 / 255, green: 0x39 / 255, blue: 0x2B / 255)
    static let heroSky = Color(red: 0x7E / 255, green: 0xC8 / 255, blue: 0xE3 / 255)
    static let heroSea = Color(red: 0x2E / 255, green: 0x86 / 255, blue: 0xC1 / 255)
    static let heroClay = Color(red: 0xB9 / 255, green: 0x77 / 255, blue: 0x0E / 255)

    static let themePrimary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x7F / 255, green: 0xD9 / 255, blue: 0x9B / 255, alpha: 1)
            : UIColor(red: 0x1B / 255, green: 0x7A / 255, blue: 0x3D / 255, alpha: 1)
    })
    static let themeOnPrimary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255, alpha: 1)
            : .white
    })
    static let themePrimaryContainer = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x0E / 255, green: 0x4A / 255, blue: 0x24 / 255, alpha: 1)
            : UIColor(red: 0xCD / 255, green: 0xEB / 255, blue: 0xD6 / 255, alpha: 1)
    })
    static let themeOnPrimaryContainer = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? .white
            : UIColor(red: 0x0E / 255, green: 0x4A / 255, blue: 0x24 / 255, alpha: 1)
    })
    static let themeSecondary = Color(red: 0xF2 / 255, green: 0xB7 / 255, blue: 0x05 / 255)
    static let themeOnSecondary = Color(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255)
    static let themeSecondaryContainer = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x4A / 255, green: 0x3C / 255, blue: 0x12 / 255, alpha: 1)
            : UIColor(red: 0xFF / 255, green: 0xE9 / 255, blue: 0xA3 / 255, alpha: 1)
    })
    static let themeOnSecondaryContainer = Color(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255)
    static let themeTertiary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xFF / 255, green: 0x8A / 255, blue: 0x7A / 255, alpha: 1)
            : UIColor(red: 0xC0 / 255, green: 0x39 / 255, blue: 0x2B / 255, alpha: 1)
    })
    static let themeOnTertiary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255, alpha: 1)
            : .white
    })
    static let themeBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x12 / 255, green: 0x14 / 255, blue: 0x0F / 255, alpha: 1)
            : UIColor(red: 0xFF / 255, green: 0xF8 / 255, blue: 0xE7 / 255, alpha: 1)
    })
    static let themeOnBackground = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xF2 / 255, green: 0xED / 255, blue: 0xE0 / 255, alpha: 1)
            : UIColor(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255, alpha: 1)
    })
    static let themeSurface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x1D / 255, green: 0x21 / 255, blue: 0x1A / 255, alpha: 1)
            : .white
    })
    static let themeOnSurface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xF2 / 255, green: 0xED / 255, blue: 0xE0 / 255, alpha: 1)
            : UIColor(red: 0x14 / 255, green: 0x11 / 255, blue: 0x0F / 255, alpha: 1)
    })
    static let themeSurfaceVariant = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x2C / 255, green: 0x31 / 255, blue: 0x28 / 255, alpha: 1)
            : UIColor(red: 0xF0 / 255, green: 0xE6 / 255, blue: 0xCC / 255, alpha: 1)
    })
    static let themeOnSurfaceVariant = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xD9 / 255, green: 0xD3 / 255, blue: 0xC4 / 255, alpha: 1)
            : UIColor(red: 0x4A / 255, green: 0x42 / 255, blue: 0x38 / 255, alpha: 1)
    })
    static let themeOutline = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x93 / 255, green: 0x8F / 255, blue: 0x99 / 255, alpha: 1)
            : UIColor(red: 0x79 / 255, green: 0x74 / 255, blue: 0x7E / 255, alpha: 1)
    })
    static let themeOutlineVariant = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x49 / 255, green: 0x45 / 255, blue: 0x4F / 255, alpha: 1)
            : UIColor(red: 0xCA / 255, green: 0xC4 / 255, blue: 0xD0 / 255, alpha: 1)
    })
    static let themeError = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xF2 / 255, green: 0xB8 / 255, blue: 0xB5 / 255, alpha: 1)
            : UIColor(red: 0xC0 / 255, green: 0x39 / 255, blue: 0x2B / 255, alpha: 1)
    })
}

/// Large, high-contrast, rounded typography tuned for pre-readers.
/// (Android sp sizes mapped to Dynamic Type text styles.)
public extension Font {
    static let heroDisplayLarge = Font.system(.largeTitle, design: .default).weight(.black)
    static let heroHeadlineLarge = Font.system(.largeTitle, design: .default).weight(.heavy)
    static let heroHeadlineMedium = Font.system(.title, design: .default).weight(.bold)
    static let heroTitleLarge = Font.system(.title2, design: .default).weight(.bold)
    static let heroTitleMedium = Font.system(.title3, design: .default).weight(.semibold)
    static let heroBodyLarge = Font.system(.body, design: .default).weight(.medium)
    static let heroBodyMedium = Font.system(.callout, design: .default)
    static let heroLabelLarge = Font.system(.headline, design: .default)
    static let heroLabelMedium = Font.system(.caption, design: .default).weight(.medium)
}
