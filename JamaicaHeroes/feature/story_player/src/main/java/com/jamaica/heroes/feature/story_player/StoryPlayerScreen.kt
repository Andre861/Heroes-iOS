package com.jamaica.heroes.feature.story_player

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.IconToggleButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.core.model.StoryLanguage
import com.jamaica.heroes.shared.R as SharedR
import com.jamaica.heroes.shared.audio.Narrator
import com.jamaica.heroes.shared.audio.StorySpeech
import com.jamaica.heroes.shared.theme.HeroGreen
import com.jamaica.heroes.shared.ui.BigEmoji
import com.jamaica.heroes.shared.ui.BigKidButton
import com.jamaica.heroes.shared.ui.ConfettiOverlay
import com.jamaica.heroes.shared.ui.KidOutlinedButton
import com.jamaica.heroes.shared.ui.PortraitSpread
import kotlinx.coroutines.launch

@Composable
fun StoryPlayerRoute(
    onBack: () -> Unit,
    onOpenRewards: () -> Unit,
    viewModel: StoryPlayerViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    StoryPlayerScreen(
        state = state,
        onBack = onBack,
        onPageChanged = viewModel::onPageChanged,
        onToggleLanguage = viewModel::toggleLanguage,
        onToggleCaptions = viewModel::toggleCaptions,
        onToggleNarration = viewModel::toggleNarration,
        onComplete = viewModel::completeStory,
        onOpenRewards = onOpenRewards
    )
}

@Composable
fun StoryPlayerScreen(
    state: StoryUiState,
    onBack: () -> Unit,
    onPageChanged: (Int) -> Unit,
    onToggleLanguage: () -> Unit,
    onToggleCaptions: () -> Unit,
    onToggleNarration: () -> Unit,
    onComplete: () -> Unit,
    onOpenRewards: () -> Unit,
    modifier: Modifier = Modifier
) {
    val hero = state.hero

    if (hero == null) {
        Box(
            modifier = modifier
                .fillMaxSize()
                .background(MaterialTheme.colorScheme.background),
            contentAlignment = Alignment.Center
        ) {
            if (state.notFound) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    BigEmoji("\uD83E\uDD14")
                    Spacer(Modifier.height(12.dp))
                    Text(
                        text = "We could not find that hero.",
                        style = MaterialTheme.typography.titleMedium
                    )
                    Spacer(Modifier.height(16.dp))
                    KidOutlinedButton(text = "Go Back", onClick = onBack)
                }
            } else {
                Text(text = "Loading...", style = MaterialTheme.typography.titleMedium)
            }
        }
        return
    }

    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val narrator = remember { Narrator(context) }
    val pagerState = rememberPagerState(pageCount = { hero.scenes.size })

    // pagerState is the single source of truth for "which page am I on".
    // The ViewModel only records it (for badge logic); it never drives the pager.
    val page = pagerState.currentPage.coerceIn(0, hero.scenes.lastIndex)
    val isLastPage = page == hero.scenes.lastIndex
    val language = state.language
    val narrationEnabled = state.narrationEnabled
    val currentPage by rememberUpdatedState(page)

    var badgeVisible by remember { mutableStateOf(false) }

    // Tear down TTS when leaving the screen so it never talks over other apps.
    DisposableEffect(Unit) {
        onDispose { narrator.shutdown() }
    }

    // Narrate the visible page whenever page, language or narration toggles change.
    LaunchedEffect(currentPage, language, narrationEnabled, hero.id) {
        narrator.stop()
        if (narrationEnabled) {
            narrator.speak(
                text = hero.caption(hero.scenes[currentPage], language),
                language = if (language == StoryLanguage.PATOIS) StorySpeech.PATOIS
                else StorySpeech.ENGLISH
            )
        }
    }

    // Gentle auto-advance when narration finishes on a page that is not the last.
    LaunchedEffect(hero.id) {
        narrator.onFinished = {
            if (currentPage < hero.scenes.lastIndex) {
                scope.launch {
                    pagerState.animateScrollToPage(currentPage + 1)
                }
            }
        }
    }

    // Report page changes to the ViewModel (bookkeeping only).
    LaunchedEffect(pagerState, hero.id) {
        snapshotFlowPage(pagerState).collect { newPage ->
            onPageChanged(newPage)
        }
    }

    Box(modifier = modifier.fillMaxSize().background(MaterialTheme.colorScheme.background)) {
        Column(modifier = Modifier.fillMaxSize().systemBarsPadding()) {
            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 4.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                IconButton(onClick = onBack, modifier = Modifier.size(48.dp)) {
                    Icon(painterResource(SharedR.drawable.ic_kid_back), contentDescription = "Back to heroes")
                }
                Text(
                    text = hero.name,
                    modifier = Modifier.weight(1f).padding(horizontal = 4.dp).semantics { heading() },
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Black,
                    color = MaterialTheme.colorScheme.primary
                )
                TextButton(
                    onClick = onToggleLanguage,
                    modifier = Modifier.heightIn(min = 48.dp).semantics {
                        contentDescription = if (language == StoryLanguage.PATOIS)
                            "Switch to English" else "Switch to Jamaican Patois"
                        stateDescription = if (language == StoryLanguage.PATOIS) "Jamaican Patois" else "English"
                    }
                ) {
                    Text(if (language == StoryLanguage.PATOIS) "PAT" else "EN", fontWeight = FontWeight.Bold)
                }
                IconToggleButton(
                    checked = state.captionsEnabled,
                    onCheckedChange = { onToggleCaptions() },
                    modifier = Modifier.size(48.dp)
                ) {
                    Icon(
                        if (state.captionsEnabled) painterResource(SharedR.drawable.ic_kid_captions) else painterResource(SharedR.drawable.ic_kid_captions_off),
                        contentDescription = "Captions"
                    )
                }
            }

            HorizontalPager(state = pagerState, modifier = Modifier.weight(1f).fillMaxWidth()) { index ->
                val scene = hero.scenes[index]
                PortraitSpread(hero, detailReserve = if (state.captionsEnabled) 132.dp else 38.dp) {
                    Text(
                        text = "Page ${scene.page} of ${hero.scenes.size}",
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.primary
                    )
                    if (state.captionsEnabled) {
                        Surface(
                            modifier = Modifier.widthIn(max = 540.dp).fillMaxWidth(),
                            shape = RoundedCornerShape(16.dp),
                            color = MaterialTheme.colorScheme.surfaceVariant
                        ) {
                            Text(
                                text = hero.caption(scene, language),
                                modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp),
                                style = MaterialTheme.typography.bodyLarge,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }

            Surface(color = MaterialTheme.colorScheme.background) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(start = 8.dp, top = 4.dp, end = 8.dp, bottom = 8.dp),
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    FilledTonalIconButton(
                        onClick = { scope.launch { pagerState.animateScrollToPage(page - 1) } },
                        enabled = page > 0 && !pagerState.isScrollInProgress,
                        modifier = Modifier.size(52.dp)
                    ) {
                        Icon(painterResource(SharedR.drawable.ic_kid_back), contentDescription = "Previous page")
                    }
                    FilledTonalIconButton(
                        onClick = {
                            narrator.speak(
                                text = hero.caption(hero.scenes[page], language),
                                language = if (language == StoryLanguage.PATOIS) StorySpeech.PATOIS
                                else StorySpeech.ENGLISH
                            )
                        },
                        enabled = !pagerState.isScrollInProgress,
                        modifier = Modifier.size(52.dp)
                    ) {
                        Icon(painterResource(SharedR.drawable.ic_kid_replay), contentDescription = "Replay narration")
                    }
                    IconToggleButton(
                        checked = narrationEnabled,
                        onCheckedChange = { onToggleNarration() },
                        modifier = Modifier.size(48.dp)
                    ) {
                        Icon(
                            if (narrationEnabled) painterResource(SharedR.drawable.ic_kid_listen) else painterResource(SharedR.drawable.ic_kid_mute),
                            contentDescription = "Auto narration"
                        )
                    }
                    Button(
                        onClick = {
                            narrator.stop()
                            if (isLastPage) {
                                onComplete()
                                badgeVisible = true
                            } else {
                                scope.launch { pagerState.animateScrollToPage(page + 1) }
                            }
                        },
                        enabled = !pagerState.isScrollInProgress,
                        modifier = Modifier.weight(1f).heightIn(min = 56.dp),
                        contentPadding = PaddingValues(horizontal = 10.dp, vertical = 8.dp)
                    ) {
                        Text(
                            if (isLastPage) "Earn badge!" else "Next page",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            textAlign = TextAlign.Center
                        )
                    }
                }
            }
        }

        // ---- Badge celebration ----------------------------------------
        AnimatedVisibility(
            visible = badgeVisible,
            enter = fadeIn() + scaleIn(initialScale = 0.7f),
            exit = fadeOut()
        ) {
            BadgeEarnedOverlay(
                hero = hero,
                onCollect = {
                    badgeVisible = false
                    onOpenRewards()
                },
                onStay = { badgeVisible = false }
            )
        }
    }
}

/**
 * Small helper that turns a pager's current page into a cold flow of page
 * indices without pulling in extra Compose APIs at the call site.
 */
private fun snapshotFlowPage(
    pagerState: androidx.compose.foundation.pager.PagerState
): kotlinx.coroutines.flow.Flow<Int> =
    androidx.compose.runtime.snapshotFlow { pagerState.currentPage }

@Composable
private fun BadgeEarnedOverlay(
    hero: Hero,
    onCollect: () -> Unit,
    onStay: () -> Unit
) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Color(0xE60E1A12)),
        contentAlignment = Alignment.Center
    ) {
        ConfettiOverlay(modifier = Modifier.fillMaxSize(), seed = hero.id.hashCode())

        Card(
            shape = RoundedCornerShape(32.dp),
            colors = CardDefaults.cardColors(containerColor = Color(0xFFFFF8E7)),
            modifier = Modifier.padding(32.dp)
        ) {
            Column(
                modifier = Modifier.padding(28.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = "YOU DID IT!",
                    style = MaterialTheme.typography.headlineLarge,
                    fontWeight = FontWeight.Black,
                    color = HeroGreen
                )
                Spacer(Modifier.height(16.dp))
                Text(text = hero.badgeSymbol, fontSize = 88.sp)
                Spacer(Modifier.height(8.dp))
                Text(
                    text = hero.badgeName,
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.ExtraBold,
                    textAlign = TextAlign.Center,
                    color = Color(0xFF14110F)
                )
                Spacer(Modifier.height(12.dp))
                Text(
                    text = hero.keyMessage,
                    style = MaterialTheme.typography.bodyLarge,
                    textAlign = TextAlign.Center,
                    color = Color(0xFF4A4238)
                )
                Spacer(Modifier.height(24.dp))
                BigKidButton(
                    text = "See My Badges",
                    emoji = "\uD83C\uDFC5",
                    onClick = onCollect,
                    modifier = Modifier.fillMaxWidth()
                )
                Spacer(Modifier.height(10.dp))
                KidOutlinedButton(
                    text = "Read Again",
                    onClick = onStay,
                    modifier = Modifier.fillMaxWidth()
                )
            }
        }
    }
}
