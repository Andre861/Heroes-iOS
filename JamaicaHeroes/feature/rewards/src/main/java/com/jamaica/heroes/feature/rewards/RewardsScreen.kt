package com.jamaica.heroes.feature.rewards

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.jamaica.heroes.shared.theme.HeroGold
import com.jamaica.heroes.shared.theme.HeroGreen
import com.jamaica.heroes.shared.ui.BigEmoji
import com.jamaica.heroes.shared.ui.BigKidButton
import com.jamaica.heroes.shared.ui.ConfettiOverlay
import com.jamaica.heroes.shared.ui.KidOutlinedButton

@Composable
fun RewardsRoute(
    onBack: () -> Unit,
    onPlayHero: (String) -> Unit,
    viewModel: RewardsViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    RewardsScreen(state = state, onBack = onBack, onPlayHero = onPlayHero)
}

@Composable
fun RewardsScreen(
    state: RewardsUiState,
    onBack: () -> Unit,
    onPlayHero: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    if (state.paradeUnlocked) {
        ParadeScreen(onBack = onBack)
        return
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .systemBarsPadding()
            .background(MaterialTheme.colorScheme.background)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(start = 8.dp, end = 16.dp, top = 16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            IconButton(
                onClick = onBack,
                modifier = Modifier
                    .size(52.dp)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.surfaceVariant)
                    .semantics { contentDescription = "Back" }
            ) {
                Text(text = "\u2190", fontSize = 26.sp, fontWeight = FontWeight.Bold)
            }
            Spacer(Modifier.size(12.dp))
            Column {
                Text(
                    text = "My Badges",
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Black,
                    color = MaterialTheme.colorScheme.onBackground
                )
                Text(
                    text = "${state.progress.completedCount} of ${state.progress.totalCount} earned",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }

        Spacer(Modifier.height(12.dp))

        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(
                start = 20.dp, end = 20.dp, bottom = 28.dp
            ),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            items(state.badges, key = { it.hero.id }) { badge ->
                BadgeRow(
                    badge = badge,
                    onPlay = { onPlayHero(badge.hero.id) }
                )
            }

            item {
                Spacer(Modifier.height(8.dp))
                Surface(
                    shape = RoundedCornerShape(24.dp),
                    color = MaterialTheme.colorScheme.surfaceVariant
                ) {
                    Column(
                        modifier = Modifier.padding(20.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        BigEmoji("\uD83C\uDF89", size = 56)
                        Spacer(Modifier.height(8.dp))
                        Text(
                            text = "Collect all 7 badges to unlock the National Heroes Day Parade!",
                            style = MaterialTheme.typography.titleMedium,
                            textAlign = TextAlign.Center,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Spacer(Modifier.height(12.dp))
                        Text(
                            text = "${7 - state.progress.completedCount} to go",
                            style = MaterialTheme.typography.bodyLarge,
                            fontWeight = FontWeight.Bold,
                            color = HeroGreen
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun BadgeRow(
    badge: BadgeUi,
    onPlay: () -> Unit
) {
    Card(
        shape = RoundedCornerShape(22.dp),
        elevation = CardDefaults.cardElevation(defaultElevation = if (badge.earned) 6.dp else 1.dp),
        colors = CardDefaults.cardColors(
            containerColor = if (badge.earned) MaterialTheme.colorScheme.surface
            else MaterialTheme.colorScheme.surfaceVariant
        ),
        modifier = Modifier
            .fillMaxWidth()
            .semantics {
                contentDescription = "${badge.hero.name}: " +
                    if (badge.earned) "badge earned" else "badge not yet earned"
            }
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(64.dp)
                    .clip(CircleShape)
                    .background(
                        if (badge.earned) HeroGold.copy(alpha = 0.35f)
                        else MaterialTheme.colorScheme.surface
                    ),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = if (badge.earned) badge.hero.badgeSymbol else "\uD83D\uDD12",
                    fontSize = 30.sp
                )
            }

            Spacer(Modifier.size(14.dp))

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = if (badge.earned) badge.hero.badgeName else "Mystery Badge",
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface
                )
                Text(
                    text = badge.hero.name,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            if (badge.earned) {
                Text(text = "\u2705", fontSize = 24.sp)
            } else {
                KidOutlinedButton(
                    text = "Play",
                    onClick = onPlay,
                    emoji = "\u25B6\uFE0F"
                )
            }
        }
    }
}

/** The grand finale: unlocked after all seven badges are earned. */
@Composable
fun ParadeScreen(
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(
                Brush.verticalGradient(
                    listOf(HeroGreen, Color(0xFF0E4A24), Color(0xFF14110F))
                )
            )
    ) {
        ConfettiOverlay(modifier = Modifier.fillMaxSize(), seed = 1962, pieceCount = 110)

        Column(
            modifier = Modifier
                .fillMaxSize()
                .systemBarsPadding()
                .padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Text(
                text = "\uD83C\uDDEF\uD83C\uDDF2",
                fontSize = 72.sp,
                textAlign = TextAlign.Center
            )
            Spacer(Modifier.height(12.dp))
            Text(
                text = "Happy National Heroes Day!",
                style = MaterialTheme.typography.headlineLarge,
                fontWeight = FontWeight.Black,
                textAlign = TextAlign.Center,
                color = HeroGold
            )
            Spacer(Modifier.height(12.dp))
            Text(
                text = "You met all seven heroes of Jamaica!",
                style = MaterialTheme.typography.titleLarge,
                textAlign = TextAlign.Center,
                color = Color.White
            )
            Spacer(Modifier.height(20.dp))
            Text(
                text = "\uD83E\uDEB6  \u2B50  \uD83D\uDC51  \u2696\uFE0F  \uD83D\uDD4A\uFE0F  \uD83D\uDCDC  \uD83D\uDD27",
                fontSize = 34.sp,
                textAlign = TextAlign.Center
            )
            Spacer(Modifier.height(24.dp))
            Text(
                text = "Nanny \u2022 Sharpe \u2022 Garvey \u2022 Gordon \u2022 Bogle \u2022 Manley \u2022 Bustamante",
                style = MaterialTheme.typography.bodyLarge,
                textAlign = TextAlign.Center,
                color = Color.White.copy(alpha = 0.92f)
            )
            Spacer(Modifier.height(36.dp))
            BigKidButton(
                text = "Back to Heroes",
                emoji = "\uD83C\uDFC5",
                onClick = onBack,
                container = HeroGold,
                contentColor = Color(0xFF14110F),
                modifier = Modifier.fillMaxWidth()
            )
        }
    }
}
