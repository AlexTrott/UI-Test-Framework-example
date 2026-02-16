// LogLevel.kt
// Core Module - Logging

package com.enterprise.testing.core.logging

/**
 * Severity levels for the framework's logging subsystem.
 * Ordered from most verbose to least verbose.
 */
enum class LogLevel(val priority: Int, val label: String) {
    DEBUG(0, "DEBUG"),
    INFO(1, "INFO"),
    WARNING(2, "WARN"),
    ERROR(3, "ERROR"),
    NONE(4, "");

    fun isAtLeast(level: LogLevel): Boolean = this.priority >= level.priority
}
