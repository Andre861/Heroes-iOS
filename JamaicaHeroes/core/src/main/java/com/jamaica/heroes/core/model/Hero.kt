package com.jamaica.heroes.core.model

/**
 * Background scenery type rendered procedurally by the shared artwork engine.
 * Keeping this an enum (instead of bitmap assets) means the app ships tiny,
 * scales to any screen, and needs no network.
 */
enum class Backdrop {
    BLUE_MOUNTAINS,
    JUNGLE,
    VILLAGE,
    SEA,
    PLANTATION,
    TOWN_SQUARE,
    CHURCH,
    COURTROOM,
    HARBOUR,
    PODIUM,
    PARADE,
    SCHOOL
}

/** Language for narration + captions. */
enum class StoryLanguage { ENGLISH, PATOIS }

/**
 * One illustrated page of a hero's story.
 *
 * @param page 1-based page number
 * @param captionEng read-along caption in English
 * @param captionPat read-along caption in Jamaican Patois
 * @param symbol large friendly glyph shown on the page (pre-reader anchor)
 * @param backdrop scenery drawn behind the glyph
 */
data class HeroScene(
    val page: Int,
    val captionEng: String,
    val captionPat: String,
    val symbol: String,
    val backdrop: Backdrop
)

/**
 * A Jamaican National Hero or National Heroine.
 */
data class Hero(
    val id: String,
    val name: String,
    val title: String,
    val heroine: Boolean,
    val keyMessage: String,
    val badgeSymbol: String,
    val badgeName: String,
    val accentArgb: Long,
    val scenes: List<HeroScene>
) {
    val displayName: String get() = if (heroine) "$name (Heroine)" else name

    fun caption(scene: HeroScene, language: StoryLanguage): String =
        when (language) {
            StoryLanguage.ENGLISH -> scene.captionEng
            StoryLanguage.PATOIS -> scene.captionPat
        }

    fun narration(language: StoryLanguage): String =
        scenes.joinToString(separator = " ") { caption(it, language) }
}
