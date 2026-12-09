package com.jamaica.heroes.core.model

import com.jamaica.heroes.core.HeroesRoster

/**
 * Snapshot of a child's progress through the hero stories.
 *
 * @param completedIds heroes whose story was listened to all the way to the last page
 * @param seenIds heroes whose story was opened at least once
 */
data class Progress(
    val completedIds: Set<String> = emptySet(),
    val seenIds: Set<String> = emptySet()
) {
    val completedCount: Int get() = completedIds.count { HeroesRoster.heroById(it) != null }

    val totalCount: Int get() = HeroesRoster.COUNT

    val percent: Int
        get() = if (totalCount == 0) 0 else (completedCount * 100) / totalCount

    val allComplete: Boolean get() = completedCount == totalCount

    fun isCompleted(heroId: String): Boolean = heroId in completedIds

    fun isSeen(heroId: String): Boolean = heroId in seenIds

    fun markSeen(heroId: String): Progress = copy(seenIds = seenIds + heroId)

    fun markCompleted(heroId: String): Progress =
        copy(seenIds = seenIds + heroId, completedIds = completedIds + heroId)
}
