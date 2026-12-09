package com.jamaica.heroes.feature.rewards

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.jamaica.heroes.core.data.HeroRepository
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.core.model.Progress
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import javax.inject.Inject

data class BadgeUi(
    val hero: Hero,
    val earned: Boolean
)

data class RewardsUiState(
    val badges: List<BadgeUi> = emptyList(),
    val progress: Progress = Progress(),
    val paradeUnlocked: Boolean = false
)

@HiltViewModel
class RewardsViewModel @Inject constructor(
    repository: HeroRepository
) : ViewModel() {

    val uiState: StateFlow<RewardsUiState> = repository.progress
        .map { progress ->
            RewardsUiState(
                badges = repository.heroes.map { hero ->
                    BadgeUi(hero = hero, earned = progress.isCompleted(hero.id))
                },
                progress = progress,
                paradeUnlocked = progress.allComplete
            )
        }
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5_000),
            initialValue = RewardsUiState(
                badges = repository.heroes.map { BadgeUi(it, false) }
            )
        )
}
