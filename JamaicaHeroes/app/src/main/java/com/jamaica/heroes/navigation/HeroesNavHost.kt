package com.jamaica.heroes.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.jamaica.heroes.feature.hero_list.HeroListRoute
import com.jamaica.heroes.feature.rewards.RewardsRoute
import com.jamaica.heroes.feature.settings.SettingsRoute
import com.jamaica.heroes.feature.story_player.StoryPlayerRoute

object Routes {
    const val HERO_LIST = "heroes"
    const val STORY = "story"
    const val REWARDS = "rewards"
    const val SETTINGS = "settings"

    const val HERO_ID_ARG = "heroId"
    const val STORY_ROUTE = "$STORY/{$HERO_ID_ARG}"

    fun story(heroId: String): String = "$STORY/$heroId"
}

@Composable
fun HeroesNavHost(
    navController: NavHostController = rememberNavController()
) {
    NavHost(
        navController = navController,
        startDestination = Routes.HERO_LIST
    ) {
        composable(Routes.HERO_LIST) {
            HeroListRoute(
                onOpenHero = { heroId -> navController.navigate(Routes.story(heroId)) },
                onOpenRewards = { navController.navigate(Routes.REWARDS) },
                onOpenSettings = { navController.navigate(Routes.SETTINGS) }
            )
        }

        composable(
            route = Routes.STORY_ROUTE,
            arguments = listOf(
                navArgument(Routes.HERO_ID_ARG) { type = NavType.StringType }
            )
        ) {
            StoryPlayerRoute(
                onBack = { navController.popBackStack() },
                onOpenRewards = {
                    navController.navigate(Routes.REWARDS) {
                        popUpTo(Routes.HERO_LIST)
                    }
                }
            )
        }

        composable(Routes.REWARDS) {
            RewardsRoute(
                onBack = { navController.popBackStack() },
                onPlayHero = { heroId ->
                    navController.navigate(Routes.story(heroId)) {
                        popUpTo(Routes.HERO_LIST)
                    }
                }
            )
        }

        composable(Routes.SETTINGS) {
            SettingsRoute(onBack = { navController.popBackStack() })
        }
    }
}
