package com.jamaica.heroes

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.ui.Modifier
import com.jamaica.heroes.navigation.HeroesNavHost
import com.jamaica.heroes.shared.theme.JamaicaHeroesTheme
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            JamaicaHeroesTheme {
                Surface(modifier = Modifier.fillMaxSize()) {
                    HeroesNavHost()
                }
            }
        }
    }
}
