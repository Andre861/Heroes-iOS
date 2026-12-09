package com.jamaica.heroes.core.data

import com.jamaica.heroes.core.HeroesRoster
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.core.model.Progress
import com.jamaica.heroes.core.model.StoryLanguage
import kotlinx.coroutines.flow.Flow
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Single source of truth for hero content and a child's progress.
 */
@Singleton
class HeroRepository @Inject constructor(
    private val dataStore: ProgressDataStore
) {
    val heroes: List<Hero> = HeroesRoster.ALL

    val progress: Flow<Progress> = dataStore.progress
    val language: Flow<StoryLanguage> = dataStore.language
    val captionsEnabled: Flow<Boolean> = dataStore.captionsEnabled
    val narrationEnabled: Flow<Boolean> = dataStore.narrationEnabled
    val soundEffectsEnabled: Flow<Boolean> = dataStore.soundEffectsEnabled

    fun heroById(id: String): Hero? = HeroesRoster.heroById(id)

    suspend fun markSeen(heroId: String) = dataStore.markSeen(heroId)

    suspend fun markCompleted(heroId: String) = dataStore.markCompleted(heroId)

    suspend fun setLanguage(language: StoryLanguage) = dataStore.setLanguage(language)

    suspend fun setCaptionsEnabled(enabled: Boolean) = dataStore.setCaptionsEnabled(enabled)

    suspend fun setNarrationEnabled(enabled: Boolean) = dataStore.setNarrationEnabled(enabled)

    suspend fun setSoundEffectsEnabled(enabled: Boolean) = dataStore.setSoundEffectsEnabled(enabled)

    suspend fun resetProgress() = dataStore.resetProgress()
}
