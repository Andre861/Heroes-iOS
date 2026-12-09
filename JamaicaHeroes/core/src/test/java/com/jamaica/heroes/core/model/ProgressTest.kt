package com.jamaica.heroes.core.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ProgressTest {

    @Test
    fun `fresh progress reports zero percent and no badges`() {
        val progress = Progress()
        assertEquals(0, progress.completedCount)
        assertEquals(0, progress.percent)
        assertFalse(progress.allComplete)
        assertFalse(progress.isCompleted("nanny"))
        assertFalse(progress.isSeen("nanny"))
    }

    @Test
    fun `markSeen does not award a badge`() {
        val progress = Progress().markSeen("nanny")
        assertTrue(progress.isSeen("nanny"))
        assertFalse(progress.isCompleted("nanny"))
        assertEquals(0, progress.completedCount)
    }

    @Test
    fun `markCompleted awards a badge and marks the hero seen`() {
        val progress = Progress().markCompleted("nanny")
        assertTrue(progress.isSeen("nanny"))
        assertTrue(progress.isCompleted("nanny"))
        assertEquals(1, progress.completedCount)
    }

    @Test
    fun `percent rounds down across the roster`() {
        var progress = Progress()
        progress = progress.markCompleted("nanny")
        // 1 of 7 == 14 percent with integer division
        assertEquals(14, progress.percent)

        progress = progress.markCompleted("sharpe")
        progress = progress.markCompleted("garvey")
        // 3 of 7 == 42 percent
        assertEquals(42, progress.percent)
    }

    @Test
    fun `completing all seven unlocks the parade`() {
        var progress = Progress()
        listOf("nanny", "sharpe", "garvey", "gordon", "bogle", "manley", "bustamante")
            .forEach { progress = progress.markCompleted(it) }

        assertEquals(7, progress.completedCount)
        assertEquals(100, progress.percent)
        assertTrue(progress.allComplete)
    }

    @Test
    fun `unknown hero ids never inflate the completed count`() {
        val progress = Progress().markCompleted("napoleon")
        assertEquals(0, progress.completedCount)
    }
}
