package com.jamaica.heroes.shared.ui

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jamaica.heroes.shared.theme.HeroGold
import com.jamaica.heroes.shared.theme.HeroGreen
import com.jamaica.heroes.shared.theme.HeroRed
import com.jamaica.heroes.shared.theme.HeroSea
import kotlin.math.cos
import kotlin.math.sin
import kotlin.random.Random

/**
 * Big, chunky, kid-friendly primary button. Minimum 64dp tall so small fingers
 * can hit it reliably.
 */
@Composable
fun BigKidButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    emoji: String? = null,
    container: Color = HeroGreen,
    contentColor: Color = Color.White,
    enabled: Boolean = true
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.height(64.dp),
        shape = RoundedCornerShape(32.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = container,
            contentColor = contentColor
        )
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            if (emoji != null) {
                Text(text = emoji, fontSize = 24.sp)
            }
            Text(
                text = text,
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.ExtraBold
            )
        }
    }
}

/** Secondary outlined button, same generous touch target. */
@Composable
fun KidOutlinedButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    emoji: String? = null
) {
    OutlinedButton(
        onClick = onClick,
        modifier = modifier.height(60.dp),
        shape = RoundedCornerShape(30.dp)
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            if (emoji != null) Text(text = emoji, fontSize = 22.sp)
            Text(text = text, style = MaterialTheme.typography.labelLarge)
        }
    }
}

/**
 * Circular progress ring showing how many hero badges the child has earned.
 */
@Composable
fun ProgressRing(
    percent: Int,
    completed: Int,
    total: Int,
    modifier: Modifier = Modifier,
    ringColor: Color = HeroGold
) {
    val safePercent = percent.coerceIn(0, 100)
    val label = "$completed of $total heroes completed, $safePercent percent"

    Box(
        modifier = modifier
            .size(120.dp)
            .semantics { contentDescription = label },
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val stroke = size.minDimension * 0.11f
            val inset = stroke / 2f
            drawArc(
                color = Color.White.copy(alpha = 0.30f),
                startAngle = -90f,
                sweepAngle = 360f,
                useCenter = false,
                topLeft = Offset(inset, inset),
                size = androidx.compose.ui.geometry.Size(
                    size.width - stroke,
                    size.height - stroke
                ),
                style = Stroke(width = stroke, cap = StrokeCap.Round)
            )
            if (safePercent > 0) {
                drawArc(
                    color = ringColor,
                    startAngle = -90f,
                    sweepAngle = 360f * (safePercent / 100f),
                    useCenter = false,
                    topLeft = Offset(inset, inset),
                    size = androidx.compose.ui.geometry.Size(
                        size.width - stroke,
                        size.height - stroke
                    ),
                    style = Stroke(width = stroke, cap = StrokeCap.Round)
                )
            }
        }
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                text = "$completed/$total",
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Black,
                color = Color.White
            )
            Text(
                text = "badges",
                style = MaterialTheme.typography.bodyMedium,
                color = Color.White.copy(alpha = 0.9f)
            )
        }
    }
}

/** Small pill showing a hero's earned badge. */
@Composable
fun BadgeChip(
    symbol: String,
    name: String,
    earned: Boolean,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .clip(RoundedCornerShape(20.dp))
            .background(
                if (earned) HeroGold.copy(alpha = 0.28f)
                else MaterialTheme.colorScheme.surfaceVariant
            )
            .padding(horizontal = 14.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(
            text = if (earned) symbol else "\u2753",
            fontSize = 22.sp
        )
        Text(
            text = if (earned) name else "Locked",
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = if (earned) FontWeight.Bold else FontWeight.Normal,
            color = if (earned) MaterialTheme.colorScheme.onSurface
            else MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}

/**
 * Full-screen deterministic confetti celebration. Purely Canvas-drawn, so no
 * extra assets or libraries are needed.
 */
@Composable
fun ConfettiOverlay(
    modifier: Modifier = Modifier,
    seed: Int = 7,
    pieceCount: Int = 70
) {
    val transition = rememberInfiniteTransition(label = "confetti")
    val progress by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 3200, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "confettiProgress"
    )

    val colors = remember {
        listOf(HeroGold, HeroGreen, HeroRed, HeroSea, Color.White, Color(0xFFF17CB0))
    }
    val pieces = remember(seed, pieceCount) {
        val rng = Random(seed)
        List(pieceCount) {
            ConfettiPiece(
                xFraction = rng.nextFloat(),
                delay = rng.nextFloat(),
                speed = 0.55f + rng.nextFloat() * 0.75f,
                size = 7f + rng.nextFloat() * 13f,
                color = colors[rng.nextInt(colors.size)],
                spin = (rng.nextFloat() - 0.5f) * 9f,
                drift = (rng.nextFloat() - 0.5f) * 0.22f
            )
        }
    }

    Canvas(modifier = modifier.fillMaxSize()) {
        pieces.forEach { piece ->
            val t = ((progress + piece.delay) % 1f) * piece.speed
            val y = t * size.height
            val x = size.width * (piece.xFraction + piece.drift * sin(t * 6.28f))
            val scale = 0.7f + 0.3f * cos(t * piece.spin * 3.14f)
            drawRect(
                color = piece.color.copy(alpha = 0.92f),
                topLeft = Offset(x, y),
                size = androidx.compose.ui.geometry.Size(
                    piece.size * kotlin.math.abs(scale),
                    piece.size
                )
            )
        }
    }
}

private data class ConfettiPiece(
    val xFraction: Float,
    val delay: Float,
    val speed: Float,
    val size: Float,
    val color: Color,
    val spin: Float,
    val drift: Float
)

/** Large centered emoji used as illustration in empty/celebration states. */
@Composable
fun BigEmoji(
    symbol: String,
    modifier: Modifier = Modifier,
    size: Int = 96
) {
    Text(
        text = symbol,
        modifier = modifier,
        fontSize = size.sp,
        textAlign = TextAlign.Center
    )
}

/** Section heading with a friendly emoji. */
@Composable
fun SectionHeader(
    emoji: String,
    title: String,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        Text(text = emoji, fontSize = 26.sp)
        Text(
            text = title,
            style = MaterialTheme.typography.titleLarge,
            color = MaterialTheme.colorScheme.onBackground
        )
    }
}
