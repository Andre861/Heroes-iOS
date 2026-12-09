package com.jamaica.heroes.feature.story_player

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.jamaica.heroes.core.data.HeroRepository
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.core.model.StoryLanguage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import javax.inject.Inject

data class StoryUiState(
    val hero: Hero? = null,
    val page: Int = 0,
    val language: StoryLanguage = StoryLanguage.ENGLISH,
    val captionsEnabled: Boolean = true,
    val narrationEnabled: Boolean = true,
    val isLastPage: Boolean = false,
    val finished: Boolean = false,
    val notFound: Boolean = false
)

@HiltViewModel
class StoryPlayerViewModel @Inject constructor(
    private val repository: HeroRepository,
    savedStateHandle: SavedStateHandle
) : ViewModel() {

    private val heroId: String = savedStateHandle.get<String>("heroId").orEmpty()

    private val _uiState = MutableStateFlow(StoryUiState())
    val uiState: StateFlow<StoryUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            val hero = repository.heroById(heroId)
            val language = repository.language.first()
            val captions = repository.captionsEnabled.first()
            val narration = repository.narrationEnabled.first()

            if (hero == null) {
                _uiState.value = StoryUiState(hero = null, notFound = true)
                return@launch
            }

            _uiState.value = StoryUiState(
                hero = hero,
                page = 0,
                language = language,
                captionsEnabled = captions,
                narrationEnabled = narration,
                isLastPage = hero.scenes.size == 1,
                finished = false
            )
            repository.markSeen(hero.id)
        }
    }

    fun onPageChanged(page: Int) {
        val state = _uiState.value
        val hero = state.hero ?: return
        val clamped = page.coerceIn(0, hero.scenes.lastIndex)
        _uiState.value = state.copy(
            page = clamped,
            isLastPage = clamped == hero.scenes.lastIndex
        )
    }

    fun toggleLanguage() {
        val state = _uiState.value
        val next = when (state.language) {
            StoryLanguage.ENGLISH -> StoryLanguage.PATOIS
            StoryLanguage.PATOIS -> StoryLanguage.ENGLISH
        }
        _uiState.value = state.copy(language = next)
        viewModelScope.launch { repository.setLanguage(next) }
    }

    fun toggleCaptions() {
        val state = _uiState.value
        val next = !state.captionsEnabled
        _uiState.value = state.copy(captionsEnabled = next)
        viewModelScope.launch { repository.setCaptionsEnabled(next) }
    }

    fun toggleNarration() {
        val state = _uiState.value
        val next = !state.narrationEnabled
        _uiState.value = state.copy(narrationEnabled = next)
        viewModelScope.launch { repository.setNarrationEnabled(next) }
    }

    /** Called when the child finishes the final page: award the badge. */
    fun completeStory() {
        val state = _uiState.value
        val hero = state.hero ?: return
        if (state.finished) return
        _uiState.value = state.copy(finished = true)
        viewModelScope.launch { repository.markCompleted(hero.id) }
    }
}
