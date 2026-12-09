package com.jamaica.heroes.feature.settings

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.jamaica.heroes.core.data.HeroRepository
import com.jamaica.heroes.core.model.StoryLanguage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import javax.inject.Inject

data class SettingsUiState(
    val language: StoryLanguage = StoryLanguage.ENGLISH,
    val captionsEnabled: Boolean = true,
    val narrationEnabled: Boolean = true,
    val soundEffectsEnabled: Boolean = true,
    val completedCount: Int = 0,
    val totalCount: Int = 7
)

@HiltViewModel
class SettingsViewModel @Inject constructor(
    private val repository: HeroRepository
) : ViewModel() {

    val uiState: StateFlow<SettingsUiState> = combine(
        repository.language,
        repository.captionsEnabled,
        repository.narrationEnabled,
        repository.soundEffectsEnabled,
        repository.progress
    ) { language, captions, narration, sfx, progress ->
        SettingsUiState(
            language = language,
            captionsEnabled = captions,
            narrationEnabled = narration,
            soundEffectsEnabled = sfx,
            completedCount = progress.completedCount,
            totalCount = progress.totalCount
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5_000),
        initialValue = SettingsUiState()
    )

    fun setLanguage(language: StoryLanguage) =
        viewModelScope.launch { repository.setLanguage(language) }

    fun setCaptionsEnabled(enabled: Boolean) =
        viewModelScope.launch { repository.setCaptionsEnabled(enabled) }

    fun setNarrationEnabled(enabled: Boolean) =
        viewModelScope.launch { repository.setNarrationEnabled(enabled) }

    fun setSoundEffectsEnabled(enabled: Boolean) =
        viewModelScope.launch { repository.setSoundEffectsEnabled(enabled) }

    fun resetProgress() = viewModelScope.launch { repository.resetProgress() }
}
