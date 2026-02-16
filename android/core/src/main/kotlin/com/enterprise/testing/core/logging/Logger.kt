// Logger.kt
// Core Module - Logging Abstraction
//
// Provides a pluggable logging facade. Ships with a Logcat logger;
// teams can inject their own LogDestination for Allure, JUnit, etc.

package com.enterprise.testing.core.logging

import com.enterprise.testing.core.config.FrameworkConfiguration
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// -- LogDestination Interface --

/**
 * Implement this interface to redirect framework logs to custom sinks.
 */
interface LogDestination {
    fun log(level: LogLevel, message: String, tag: String)
}

// -- Default Console Logger --

/**
 * Prints formatted log messages to stdout (visible in Logcat and CI).
 */
class ConsoleLogDestination : LogDestination {
    private val dateFormat = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US)

    override fun log(level: LogLevel, message: String, tag: String) {
        val timestamp = dateFormat.format(Date())
        println("[$timestamp] [${level.label}] [$tag] $message")
    }
}

// -- Logger Singleton --

/**
 * Central logging facade for all framework components.
 *
 * Usage:
 *   Logger.info("Tapping login button", tag = "LoginRobot")
 *   Logger.error("Element not found: $identifier")
 *
 * Custom destination:
 *   Logger.destination = MyAllureLogDestination()
 */
object Logger {

    /** Pluggable output sink. Defaults to console. */
    var destination: LogDestination = ConsoleLogDestination()

    fun debug(message: String, tag: String = "Framework") {
        emit(LogLevel.DEBUG, message, tag)
    }

    fun info(message: String, tag: String = "Framework") {
        emit(LogLevel.INFO, message, tag)
    }

    fun warning(message: String, tag: String = "Framework") {
        emit(LogLevel.WARNING, message, tag)
    }

    fun error(message: String, tag: String = "Framework") {
        emit(LogLevel.ERROR, message, tag)
    }

    private fun emit(level: LogLevel, message: String, tag: String) {
        if (level.isAtLeast(FrameworkConfiguration.logLevel)) {
            destination.log(level, message, tag)
        }
    }
}
