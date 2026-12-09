package com.jamaica.heroes.shared.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

// Jamaica flag inspired palette
val HeroGreen = Color(0xFF1B7A3D)
val HeroGreenDark = Color(0xFF0E4A24)
val HeroGold = Color(0xFFF2B705)
val HeroBlack = Color(0xFF14110F)
val HeroParchment = Color(0xFFFFF8E7)
val HeroRed = Color(0xFFC0392B)
val HeroSky = Color(0xFF7EC8E3)
val HeroSea = Color(0xFF2E86C1)
val HeroClay = Color(0xFFB9770E)

private val LightScheme = lightColorScheme(
    primary = HeroGreen,
    onPrimary = Color.White,
    primaryContainer = Color(0xFFCDEBD6),
    onPrimaryContainer = HeroGreenDark,
    secondary = HeroGold,
    onSecondary = HeroBlack,
    secondaryContainer = Color(0xFFFFE9A3),
    onSecondaryContainer = HeroBlack,
    tertiary = HeroRed,
    onTertiary = Color.White,
    background = HeroParchment,
    onBackground = HeroBlack,
    surface = Color.White,
    onSurface = HeroBlack,
    surfaceVariant = Color(0xFFF0E6CC),
    onSurfaceVariant = Color(0xFF4A4238),
    error = HeroRed,
    onError = Color.White
)

private val DarkScheme = darkColorScheme(
    primary = Color(0xFF7FD99B),
    onPrimary = HeroBlack,
    primaryContainer = HeroGreenDark,
    onPrimaryContainer = Color.White,
    secondary = HeroGold,
    onSecondary = HeroBlack,
    tertiary = Color(0xFFFF8A7A),
    background = Color(0xFF12140F),
    onBackground = Color(0xFFF2EDE0),
    surface = Color(0xFF1D211A),
    onSurface = Color(0xFFF2EDE0),
    surfaceVariant = Color(0xFF2C3128),
    onSurfaceVariant = Color(0xFFD9D3C4)
)

/**
 * Large, high-contrast, rounded typography tuned for pre-readers:
 * big sizes, generous line height, no hairline weights.
 */
private val HeroTypography = Typography(
    displayLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Black,
        fontSize = 48.sp,
        lineHeight = 54.sp
    ),
    headlineLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.ExtraBold,
        fontSize = 34.sp,
        lineHeight = 40.sp
    ),
    headlineMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 28.sp,
        lineHeight = 34.sp
    ),
    titleLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 23.sp,
        lineHeight = 30.sp
    ),
    titleMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.SemiBold,
        fontSize = 20.sp,
        lineHeight = 26.sp
    ),
    bodyLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 20.sp,
        lineHeight = 30.sp
    ),
    bodyMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Normal,
        fontSize = 17.sp,
        lineHeight = 26.sp
    ),
    labelLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Bold,
        fontSize = 18.sp,
        lineHeight = 24.sp
    )
)

@Composable
fun JamaicaHeroesTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit
) {
    MaterialTheme(
        colorScheme = if (darkTheme) DarkScheme else LightScheme,
        typography = HeroTypography,
        content = content
    )
}
