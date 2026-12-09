package com.jamaica.heroes.shared.artwork

import androidx.annotation.DrawableRes
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.shared.R

private enum class Portrait(
    val heroId: String,
    @DrawableRes val image: Int,
    val isHistoricalLikeness: Boolean = false
) {
    NANNY("nanny", R.drawable.portrait_nanny, isHistoricalLikeness = true),
    SHARPE("sharpe", R.drawable.portrait_sharpe, isHistoricalLikeness = true),
    GARVEY("garvey", R.drawable.portrait_garvey),
    GORDON("gordon", R.drawable.portrait_gordon),
    BOGLE("bogle", R.drawable.portrait_bogle, isHistoricalLikeness = true),
    MANLEY("manley", R.drawable.portrait_manley),
    BUSTAMANTE("bustamante", R.drawable.portrait_bustamante)
}

// All seven original JIS files are 700 × 711 px.
private const val PortraitRatio = 700f / 711f

/** A full, uncropped JIS portrait with its credit outside the image. */
@Composable
fun HeroPortrait(hero: Hero, modifier: Modifier = Modifier) {
    val portrait = Portrait.entries.firstOrNull { it.heroId == hero.id }
    if (portrait == null) {
        HeroArtwork(scene = hero.scenes.first(), modifier = modifier.aspectRatio(PortraitRatio), description = hero.title)
        return
    }
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(16.dp),
        color = MaterialTheme.colorScheme.surface,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant)
    ) {
        Column(
            modifier = Modifier.padding(start = 6.dp, top = 6.dp, end = 6.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Image(
                painter = painterResource(portrait.image),
                contentDescription = stringResource(
                    if (portrait.isHistoricalLikeness) R.string.jis_likeness_description
                    else R.string.jis_portrait_description,
                    hero.title
                ),
                modifier = Modifier.fillMaxWidth().aspectRatio(PortraitRatio),
                contentScale = ContentScale.Fit
            )
            Text(
                text = stringResource(
                    if (portrait.isHistoricalLikeness) R.string.jis_likeness_credit
                    else R.string.jis_portrait_credit
                ),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
                modifier = Modifier.clearAndSetSemantics {}.padding(horizontal = 6.dp, vertical = 4.dp)
            )
        }
    }
}
