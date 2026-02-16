// TestTags.kt
// Testing Support Module - Test Tagging & Categorization

package com.enterprise.testing.support

/**
 * Test category tags for filtering and sharding.
 */
enum class TestTag(val key: String) {
    SMOKE("smoke"),
    REGRESSION("regression"),
    P0("p0"),
    P1("p1"),
    P2("p2"),
    LOGIN("login"),
    ONBOARDING("onboarding"),
    SETTINGS("settings"),
    PAYMENTS("payments");
}

/**
 * Annotation for tagging test classes or methods.
 * Used with custom JUnit runners for CI filtering.
 */
@Target(AnnotationTarget.CLASS, AnnotationTarget.FUNCTION)
@Retention(AnnotationRetention.RUNTIME)
annotation class Tags(vararg val tags: TestTag)

object TestTagFilter {

    /**
     * Returns true if the given tag is included in the current test run.
     *
     * Controlled by the `TEST_TAGS` system property (comma-separated).
     * If unset, ALL tags are considered active.
     */
    fun shouldRun(tag: TestTag): Boolean {
        val tagsEnv = System.getProperty("TEST_TAGS") ?: return true
        val activeTags = tagsEnv.split(",").map { it.trim() }.toSet()
        return activeTags.contains(tag.key)
    }

    fun shouldRunAll(tags: List<TestTag>): Boolean = tags.all { shouldRun(it) }

    fun shouldRunAny(tags: List<TestTag>): Boolean = tags.any { shouldRun(it) }
}
