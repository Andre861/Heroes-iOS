package com.jamaica.heroes.feature.hero_list

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Button
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.shared.R as SharedR
import com.jamaica.heroes.shared.ui.PortraitSpread
import kotlinx.coroutines.launch

@Composable
fun HeroListRoute(
    onOpenHero: (String) -> Unit,
    onOpenRewards: () -> Unit,
    onOpenSettings: () -> Unit,
    viewModel: HeroListViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    HeroListScreen(state, onOpenHero, onOpenRewards, onOpenSettings)
}

@Composable
fun HeroListScreen(
    state: HeroListUiState,
    onOpenHero: (String) -> Unit,
    onOpenRewards: () -> Unit,
    onOpenSettings: () -> Unit,
    modifier: Modifier = Modifier
) {
    val pagerState = rememberPagerState(pageCount = { state.cards.size })
    val scope = rememberCoroutineScope()
    val page = pagerState.currentPage
    val card = state.cards.getOrNull(page)
    Column(
        modifier = modifier.fillMaxSize().background(MaterialTheme.colorScheme.background).systemBarsPadding(),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Row(
            modifier = Modifier.fillMaxWidth().padding(start = 16.dp, end = 8.dp, top = 4.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Heroes of Jamaica",
                modifier = Modifier.weight(1f).semantics { heading() },
                style = MaterialTheme.typography.titleLarge,
                color = MaterialTheme.colorScheme.primary,
                fontWeight = FontWeight.Black
            )
            IconButton(
                onClick = onOpenRewards,
                modifier = Modifier.size(48.dp).semantics {
                    stateDescription = "${state.progress.completedCount} of ${state.cards.size} badges earned"
                }
            ) {
                Icon(painterResource(SharedR.drawable.ic_kid_star), contentDescription = "My badges", tint = MaterialTheme.colorScheme.primary)
            }
            IconButton(onClick = onOpenSettings, modifier = Modifier.size(48.dp)) {
                Icon(painterResource(SharedR.drawable.ic_kid_settings), contentDescription = "Grown-ups: settings")
            }
        }

        HorizontalPager(
            state = pagerState,
            key = { index -> state.cards[index].hero.id },
            modifier = Modifier.weight(1f).fillMaxWidth()
        ) { index ->
            val hero = state.cards[index].hero
            PortraitSpread(
                hero = hero,
                detailReserve = 94.dp,
                onPortraitClick = { onOpenHero(hero.id) }
            ) {
                HeroName(hero)
            }
        }

        if (card != null) {
            Column(
                modifier = Modifier.widthIn(max = 540.dp).fillMaxWidth()
                    .padding(start = 14.dp, end = 14.dp, bottom = 8.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Button(
                    onClick = { onOpenHero(card.hero.id) },
                    modifier = Modifier.fillMaxWidth().heightIn(min = 60.dp)
                ) {
                    Icon(painterResource(SharedR.drawable.ic_kid_listen), contentDescription = null)
                    Text(
                        text = if (card.completed) "Listen again" else "Listen to the story",
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.padding(start = 10.dp)
                    )
                }
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 6.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    FilledTonalIconButton(
                        onClick = { scope.launch { pagerState.animateScrollToPage(page - 1) } },
                        enabled = page > 0 && !pagerState.isScrollInProgress,
                        modifier = Modifier.size(52.dp)
                    ) {
                        Icon(painterResource(SharedR.drawable.ic_kid_back), contentDescription = "Previous hero")
                    }
                    Column(
                        modifier = Modifier.weight(1f).padding(horizontal = 6.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            repeat(state.cards.size) { index ->
                                val active = index == page
                                Box(
                                    modifier = Modifier.size(if (active) 11.dp else 7.dp).background(
                                        color = if (active) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.outline,
                                        shape = CircleShape
                                    )
                                )
                            }
                        }
                        Text("Hero ${page + 1} of ${state.cards.size}", style = MaterialTheme.typography.labelLarge)
                    }
                    FilledTonalIconButton(
                        onClick = { scope.launch { pagerState.animateScrollToPage(page + 1) } },
                        enabled = page < state.cards.lastIndex && !pagerState.isScrollInProgress,
                        modifier = Modifier.size(52.dp)
                    ) {
                        Icon(painterResource(SharedR.drawable.ic_kid_next), contentDescription = "Next hero")
                    }
                }
            }
        }
    }
}

@Composable
private fun HeroName(hero: Hero) {
    Column(
        modifier = Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(2.dp)
    ) {
        Text(
            text = if (hero.heroine) "National Heroine" else "National Hero",
            style = MaterialTheme.typography.labelLarge,
            color = MaterialTheme.colorScheme.primary
        )
        Text(
            text = hero.title,
            modifier = Modifier.semantics { heading() },
            textAlign = TextAlign.Center,
            style = MaterialTheme.typography.headlineMedium,
            fontWeight = FontWeight.Black
        )
    }
}
