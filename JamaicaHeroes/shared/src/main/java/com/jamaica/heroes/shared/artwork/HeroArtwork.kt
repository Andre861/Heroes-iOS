package com.jamaica.heroes.shared.artwork

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jamaica.heroes.core.model.Backdrop
import com.jamaica.heroes.core.model.HeroScene
import com.jamaica.heroes.shared.theme.HeroBlack
import com.jamaica.heroes.shared.theme.HeroGold
import com.jamaica.heroes.shared.theme.HeroGreen
import kotlin.math.abs
import kotlin.math.sin

/**
 * A paletted scenery description. Scenery is drawn procedurally with Canvas so
 * the app ships no large bitmaps: it stays tiny, crisp on every screen, and
 * works completely offline.
 */
private data class Palette(
    val skyTop: Color,
    val skyBottom: Color,
    val hillFar: Color,
    val hillNear: Color,
    val ground: Color,
    val hasSun: Boolean = true
)

private fun paletteFor(backdrop: Backdrop): Palette = when (backdrop) {
    Backdrop.BLUE_MOUNTAINS -> Palette(
        skyTop = Color(0xFF6FB3D9),
        skyBottom = Color(0xFFBFE3F0),
        hillFar = Color(0xFF4A6FA5),
        hillNear = Color(0xFF2C4A6E),
        ground = Color(0xFF35502F)
    )
    Backdrop.JUNGLE -> Palette(
        skyTop = Color(0xFF9FD98B),
        skyBottom = Color(0xFFF5F0A8),
        hillFar = Color(0xFF3F8B45),
        hillNear = Color(0xFF23612C),
        ground = Color(0xFF1B4A22)
    )
    Backdrop.VILLAGE -> Palette(
        skyTop = Color(0xFFF6CE7E),
        skyBottom = Color(0xFFFDEBB8),
        hillFar = Color(0xFFA98055),
        hillNear = Color(0xFF7C5B37),
        ground = Color(0xFF8FA75A)
    )
    Backdrop.SEA -> Palette(
        skyTop = Color(0xFF8FC9E8),
        skyBottom = Color(0xFFD9EEF9),
        hillFar = Color(0xFF2E86C1),
        hillNear = Color(0xFF1B5E86),
        ground = Color(0xFF14405E)
    )
    Backdrop.PLANTATION -> Palette(
        skyTop = Color(0xFFF7D77E),
        skyBottom = Color(0xFFFCEFC0),
        hillFar = Color(0xFF8AA44E),
        hillNear = Color(0xFF5F7A34),
        ground = Color(0xFF6B6B33)
    )
    Backdrop.TOWN_SQUARE -> Palette(
        skyTop = Color(0xFFEFD9A8),
        skyBottom = Color(0xFFFBF0D6),
        hillFar = Color(0xFFB49A6C),
        hillNear = Color(0xFF8A7451),
        ground = Color(0xFFC2B48C)
    )
    Backdrop.CHURCH -> Palette(
        skyTop = Color(0xFFBFD8F2),
        skyBottom = Color(0xFFEAF2FB),
        hillFar = Color(0xFF9DA9BF),
        hillNear = Color(0xFF6F7B92),
        ground = Color(0xFF8B9A63)
    )
    Backdrop.COURTROOM -> Palette(
        skyTop = Color(0xFFD9C9E8),
        skyBottom = Color(0xFFF1E8F7),
        hillFar = Color(0xFF8F7BA8),
        hillNear = Color(0xFF6A5880),
        ground = Color(0xFF9E8FAF),
        hasSun = false
    )
    Backdrop.HARBOUR -> Palette(
        skyTop = Color(0xFF7FC4E8),
        skyBottom = Color(0xFFDDF1FA),
        hillFar = Color(0xFF3C8FB8),
        hillNear = Color(0xFF276B8C),
        ground = Color(0xFF2C6C8A)
    )
    Backdrop.PODIUM -> Palette(
        skyTop = Color(0xFFF5C86B),
        skyBottom = Color(0xFFFDE7AE),
        hillFar = Color(0xFFC9A24A),
        hillNear = Color(0xFF9B7C34),
        ground = Color(0xFFB8A24F)
    )
    Backdrop.PARADE -> Palette(
        skyTop = Color(0xFF6EC1E4),
        skyBottom = Color(0xFFFFF1C2),
        hillFar = Color(0xFF3E9B5F),
        hillNear = Color(0xFF25703F),
        ground = Color(0xFF2F8A4E)
    )
    Backdrop.SCHOOL -> Palette(
        skyTop = Color(0xFFA8D8F0),
        skyBottom = Color(0xFFE9F6FD),
        hillFar = Color(0xFF7FA96B),
        hillNear = Color(0xFF5C8550),
        ground = Color(0xFF97B96F)
    )
}

private fun DrawScope.drawSun(color: Color) {
    val radius = size.minDimension * 0.10f
    val center = Offset(size.width * 0.78f, size.height * 0.20f)
    drawCircle(color = color.copy(alpha = 0.28f), radius = radius * 2.1f, center = center)
    drawCircle(color = color, radius = radius, center = center)
}

private fun DrawScope.drawHills(palette: Palette) {
    // Far hills: gentle rolling silhouette.
    val farPath = Path().apply {
        moveTo(0f, size.height * 0.62f)
        val steps = 24
        for (i in 0..steps) {
            val x = size.width * i / steps
            val y = size.height * (0.60f + 0.06f * sin(i * 0.9f).toFloat())
            lineTo(x, y)
        }
        lineTo(size.width, size.height)
        lineTo(0f, size.height)
        close()
    }
    drawPath(farPath, color = palette.hillFar.copy(alpha = 0.75f))

    // Near hills: steeper, nearer.
    val nearPath = Path().apply {
        moveTo(0f, size.height * 0.74f)
        val steps = 16
        for (i in 0..steps) {
            val x = size.width * i / steps
            val y = size.height * (0.73f + 0.07f * sin(i * 1.4f + 2f).toFloat())
            lineTo(x, y)
        }
        lineTo(size.width, size.height)
        lineTo(0f, size.height)
        close()
    }
    drawPath(nearPath, color = palette.hillNear.copy(alpha = 0.85f))

    drawRect(
        color = palette.ground.copy(alpha = 0.55f),
        topLeft = Offset(0f, size.height * 0.86f),
        size = Size(size.width, size.height * 0.14f)
    )
}

private fun DrawScope.drawClouds() {
    val puffs = listOf(
        Triple(0.18f, 0.14f, 0.075f),
        Triple(0.38f, 0.09f, 0.055f),
        Triple(0.62f, 0.17f, 0.065f)
    )
    puffs.forEach { (fx, fy, fr) ->
        val c = Offset(size.width * fx, size.height * fy)
        val r = size.minDimension * fr
        drawCircle(Color.White.copy(alpha = 0.55f), r, c)
        drawCircle(Color.White.copy(alpha = 0.45f), r * 0.8f, c + Offset(r * 0.9f, r * 0.15f))
        drawCircle(Color.White.copy(alpha = 0.40f), r * 0.7f, c + Offset(-r * 0.85f, r * 0.2f))
    }
}

/**
 * Renders one illustrated story page: sky gradient, sun, clouds, layered hills
 * and a large friendly symbol that anchors the page for pre-readers.
 */
@Composable
fun HeroArtwork(
    scene: HeroScene,
    modifier: Modifier = Modifier,
    showSymbol: Boolean = true,
    description: String? = null
) {
    val palette = remember(scene.backdrop) { paletteFor(scene.backdrop) }
    val label = description ?: scene.symbol

    Box(
        modifier = modifier.semantics {
            if (description != null) contentDescription = label
        },
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            drawRect(
                brush = Brush.verticalGradient(
                    colors = listOf(palette.skyTop, palette.skyBottom),
                    startY = 0f,
                    endY = size.height
                )
            )
            if (palette.hasSun) {
                drawSun(HeroGold)
                drawClouds()
            }
            drawHills(palette)
        }

        if (showSymbol) {
            Text(
                text = scene.symbol,
                fontSize = 104.sp,
                textAlign = TextAlign.Center,
                color = MaterialTheme.colorScheme.onBackground
            )
        }
    }
}

/**
 * Compact circular "thumb" of a scene, used on hero cards.
 */
@Composable
fun SceneThumb(
    scene: HeroScene,
    modifier: Modifier = Modifier,
    symbolSize: Int = 56
) {
    Box(modifier = modifier, contentAlignment = Alignment.Center) {
        HeroArtwork(
            scene = scene,
            modifier = Modifier.fillMaxSize(),
            showSymbol = false
        )
        Text(
            text = scene.symbol,
            fontSize = symbolSize.sp,
            textAlign = TextAlign.Center
        )
    }
}

/** Decorative Jamaican flag ribbon used as a divider on the home screen. */
@Composable
fun JamaicaRibbon(modifier: Modifier = Modifier) {
    Canvas(modifier = modifier.size(width = 120.dp, height = 12.dp)) {
        val w = size.width / 3f
        drawRect(HeroGreen, Offset(0f, 0f), Size(w, size.height))
        drawRect(HeroBlack, Offset(w, 0f), Size(w, size.height))
        drawRect(HeroGold, Offset(w * 2f, 0f), Size(w, size.height))
    }
}

/** Wobble helper used by celebration animations. */
internal fun wobble(progress: Float, phase: Float = 0f): Float =
    sin((progress * 6.28318f) + phase).let { if (abs(it) < 0.001f) 0f else it }
