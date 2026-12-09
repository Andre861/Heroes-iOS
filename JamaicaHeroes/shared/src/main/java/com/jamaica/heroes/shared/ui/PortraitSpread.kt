package com.jamaica.heroes.shared.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.jamaica.heroes.core.model.Hero
import com.jamaica.heroes.shared.artwork.HeroPortrait

/** Sizes the portrait before laying out text. On wide, short windows the text moves beside it. */
@Composable
fun PortraitSpread(
    hero: Hero,
    detailReserve: Dp,
    modifier: Modifier = Modifier,
    onPortraitClick: (() -> Unit)? = null,
    detail: @Composable () -> Unit
) {
    val portraitAction = if (onPortraitClick == null) Modifier else Modifier.clickable(
        role = Role.Button,
        onClickLabel = "Open story",
        onClick = onPortraitClick
    )
    BoxWithConstraints(modifier = modifier.fillMaxSize().padding(horizontal = 8.dp)) {
        val split = maxWidth >= 540.dp && maxWidth > maxHeight * 1.35f
        if (split) {
            val portraitWidth = minOf(maxWidth * 0.47f, (maxHeight - 34.dp).coerceAtLeast(136.dp), 540.dp)
            Row(
                modifier = Modifier.fillMaxSize().padding(vertical = 4.dp),
                horizontalArrangement = Arrangement.spacedBy(20.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(
                    modifier = Modifier.width(portraitWidth).fillMaxHeight().verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.Center
                ) {
                    HeroPortrait(hero, Modifier.fillMaxWidth().then(portraitAction))
                }
                Column(
                    modifier = Modifier.weight(1f).fillMaxHeight().verticalScroll(rememberScrollState()),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center
                ) { detail() }
            }
        } else {
            val portraitWidth = minOf(maxWidth, (maxHeight - detailReserve - 32.dp).coerceAtLeast(200.dp), 540.dp)
            Column(
                modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(vertical = 8.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(12.dp, Alignment.CenterVertically)
            ) {
                HeroPortrait(hero, Modifier.width(portraitWidth).then(portraitAction))
                detail()
            }
        }
    }
}
