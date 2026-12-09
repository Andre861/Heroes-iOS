package com.jamaica.heroes.feature.hero_list

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.jamaica.heroes.core.data.HeroRepository
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.core.model.Progress
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import javax.inject.Inject

data class HeroCardUiState(
    val hero: Hero,
    val completed: Boolean,
    val seen: Boolean
)

data class HeroListUiState(
    val cards: List<HeroCardUiState> = emptyList(),
    val progress: Progress = Progress(),
    val loading: Boolean = true
)

@HiltViewModel
class HeroListViewModel @Inject constructor(
    repository: HeroRepository
) : ViewModel() {

    val heroRepository: HeroRepository = repository

    val uiState: StateFlow<HeroListUiState> = combine(
        repository.progress,
        repository.language
    ) { progress, _ ->
        HeroListUiState(
            cards = repository.heroes.map { hero ->
                HeroCardUiState(
                    hero = hero,
                    completed = progress.isCompleted(hero.id),
                    seen = progress.isSeen(hero.id)
                )
            },
            progress = progress,
            loading = false
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5_000),
        initialValue = HeroListUiState(
            cards = repository.heroes.map { HeroCardUiState(it, false, false) },
            loading = true
        )
    )
}
