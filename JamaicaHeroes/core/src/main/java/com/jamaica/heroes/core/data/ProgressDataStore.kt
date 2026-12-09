package com.jamaica.heroes.core.data

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.emptyPreferences
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.core.stringSetPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import com.jamaica.heroes.core.model.Progress
import com.jamaica.heroes.core.model.StoryLanguage
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.map
import java.io.IOException

private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "jamaica_heroes_prefs")

/**
 * Persists a child's progress, language choice and accessibility preferences
 * across app launches. DataStore is used (not SharedPreferences) so reads and
 * writes are async and never block the main thread.
 */
class ProgressDataStore(private val context: Context) {

    private object Keys {
        val COMPLETED = stringSetPreferencesKey("completed_hero_ids")
        val SEEN = stringSetPreferencesKey("seen_hero_ids")
        val LANGUAGE = stringPreferencesKey("story_language")
        val CAPTIONS = booleanPreferencesKey("captions_enabled")
        val NARRATION = booleanPreferencesKey("narration_enabled")
        val SOUND_EFFECTS = booleanPreferencesKey("sound_effects_enabled")
    }

    val progress: Flow<Progress> = context.dataStore.data
        .catch { throwable ->
            if (throwable is IOException) emit(emptyPreferences()) else throw throwable
        }
        .map { prefs ->
            Progress(
                completedIds = prefs[Keys.COMPLETED].orEmpty(),
                seenIds = prefs[Keys.SEEN].orEmpty()
            )
        }

    val language: Flow<StoryLanguage> = context.dataStore.data
        .catch { throwable ->
            if (throwable is IOException) emit(emptyPreferences()) else throw throwable
        }
        .map { prefs ->
            when (prefs[Keys.LANGUAGE]) {
                StoryLanguage.PATOIS.name -> StoryLanguage.PATOIS
                else -> StoryLanguage.ENGLISH
            }
        }

    val captionsEnabled: Flow<Boolean> = preferenceFlow(Keys.CAPTIONS, default = true)
    val narrationEnabled: Flow<Boolean> = preferenceFlow(Keys.NARRATION, default = true)
    val soundEffectsEnabled: Flow<Boolean> = preferenceFlow(Keys.SOUND_EFFECTS, default = true)

    private fun preferenceFlow(key: Preferences.Key<Boolean>, default: Boolean): Flow<Boolean> =
        context.dataStore.data
            .catch { throwable ->
                if (throwable is IOException) emit(emptyPreferences()) else throw throwable
            }
            .map { prefs -> prefs[key] ?: default }

    suspend fun markSeen(heroId: String) {
        context.dataStore.edit { prefs ->
            prefs[Keys.SEEN] = prefs[Keys.SEEN].orEmpty() + heroId
        }
    }

    suspend fun markCompleted(heroId: String) {
        context.dataStore.edit { prefs ->
            prefs[Keys.COMPLETED] = prefs[Keys.COMPLETED].orEmpty() + heroId
            prefs[Keys.SEEN] = prefs[Keys.SEEN].orEmpty() + heroId
        }
    }

    suspend fun setLanguage(language: StoryLanguage) {
        context.dataStore.edit { prefs -> prefs[Keys.LANGUAGE] = language.name }
    }

    suspend fun setCaptionsEnabled(enabled: Boolean) {
        context.dataStore.edit { prefs -> prefs[Keys.CAPTIONS] = enabled }
    }

    suspend fun setNarrationEnabled(enabled: Boolean) {
        context.dataStore.edit { prefs -> prefs[Keys.NARRATION] = enabled }
    }

    suspend fun setSoundEffectsEnabled(enabled: Boolean) {
        context.dataStore.edit { prefs -> prefs[Keys.SOUND_EFFECTS] = enabled }
    }

    suspend fun resetProgress() {
        context.dataStore.edit { prefs ->
            prefs.remove(Keys.COMPLETED)
            prefs.remove(Keys.SEEN)
        }
    }
}
