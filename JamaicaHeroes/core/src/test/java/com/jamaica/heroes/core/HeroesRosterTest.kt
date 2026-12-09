package com.jamaica.heroes.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class HeroesRosterTest {

    @Test
    fun `roster contains exactly seven heroes`() {
        assertEquals(7, HeroesRoster.COUNT)
        assertEquals(7, HeroesRoster.ALL.size)
    }

    @Test
    fun `hero ids are unique`() {
        val ids = HeroesRoster.ALL.map { it.id }
        assertEquals(ids.size, ids.toSet().size)
    }

    @Test
    fun `every hero has four scenes numbered one to four`() {
        HeroesRoster.ALL.forEach { hero ->
            assertEquals("${hero.id} scene count", 4, hero.scenes.size)
            assertEquals(
                "${hero.id} page numbers",
                listOf(1, 2, 3, 4),
                hero.scenes.map { it.page }
            )
        }
    }

    @Test
    fun `every scene has english and patois captions`() {
        HeroesRoster.ALL.forEach { hero ->
            hero.scenes.forEach { scene ->
                assertTrue("${hero.id} p${scene.page} english", scene.captionEng.isNotBlank())
                assertTrue("${hero.id} p${scene.page} patois", scene.captionPat.isNotBlank())
                assertTrue("${hero.id} p${scene.page} symbol", scene.symbol.isNotBlank())
            }
        }
    }

    @Test
    fun `nanny is the only heroine`() {
        val heroines = HeroesRoster.ALL.filter { it.heroine }
        assertEquals(1, heroines.size)
        assertEquals("nanny", heroines.first().id)
    }

    @Test
    fun `roster titles match the seven JIS hero profiles`() {
        assertEquals(
            mapOf(
                "nanny" to "Nanny of the Maroons",
                "sharpe" to "Samuel Sharpe",
                "garvey" to "Marcus Mosiah Garvey",
                "gordon" to "George William Gordon",
                "bogle" to "Paul Bogle",
                "manley" to "Norman Washington Manley",
                "bustamante" to "Sir Alexander Bustamante"
            ),
            HeroesRoster.ALL.associate { it.id to it.title }
        )
    }

    @Test
    fun `both languages keep the documented names and dates on the relevant pages`() {
        val anchors = mapOf(
            "nanny" to (1 to "Windward Maroons"),
            "sharpe" to (2 to "1831"),
            "garvey" to (2 to "1914"),
            "gordon" to (2 to "House of Assembly"),
            "bogle" to (3 to "1865"),
            "manley" to (2 to "1938"),
            "bustamante" to (3 to "1962")
        )
        anchors.forEach { (id, anchor) ->
            val (page, term) = anchor
            val scene = HeroesRoster.requireHero(id).scenes.single { it.page == page }
            assertTrue("$id p$page English omits $term", term in scene.captionEng)
            assertTrue("$id p$page Patois omits $term", term in scene.captionPat)
        }
    }

    @Test
    fun `heroById finds known heroes and rejects unknown ones`() {
        assertNotNull(HeroesRoster.heroById("bogle"))
        assertEquals("Paul Bogle", HeroesRoster.heroById("bogle")?.name)
        assertNull(HeroesRoster.heroById("napoleon"))
    }

    @Test
    fun `narration joins all scene captions in order`() {
        val hero = HeroesRoster.requireHero("nanny")
        val english = hero.narration(com.jamaica.heroes.core.model.StoryLanguage.ENGLISH)
        hero.scenes.forEach { scene ->
            assertTrue(english.contains(scene.captionEng))
        }
    }

    @Test
    fun `patois narration differs from english narration`() {
        val hero = HeroesRoster.requireHero("sharpe")
        val english = hero.narration(com.jamaica.heroes.core.model.StoryLanguage.ENGLISH)
        val patois = hero.narration(com.jamaica.heroes.core.model.StoryLanguage.PATOIS)
        assertTrue(english != patois)
    }
}
