// ScreenshotCapture.kt
// Platform Adapter Module - Screenshot Utility

package com.enterprise.testing.platform.screen

import androidx.test.uiautomator.UiDevice
import com.enterprise.testing.core.assertion.AssertionReportingHook
import com.enterprise.testing.core.logging.Logger
import java.io.File

/**
 * Utility for capturing screenshots using UIAutomator.
 */
object ScreenshotCapture {

    private var device: UiDevice? = null
    private var outputDir: File? = null

    /** Must be called during test setup. */
    fun initialize(device: UiDevice, outputDir: File) {
        this.device = device
        this.outputDir = outputDir
    }

    /**
     * Captures a full-screen screenshot and saves it to the output directory.
     * Returns the file path of the saved screenshot.
     */
    fun capture(name: String): File? {
        val dev = device ?: run {
            Logger.error("ScreenshotCapture not initialized. Call initialize() first.")
            return null
        }
        val dir = outputDir ?: return null

        val sanitizedName = name.replace(Regex("[^a-zA-Z0-9_-]"), "_")
        val file = File(dir, "${sanitizedName}_${System.currentTimeMillis()}.png")

        return if (dev.takeScreenshot(file)) {
            Logger.info("Screenshot captured: ${file.absolutePath}")
            file
        } else {
            Logger.error("Screenshot capture failed: $name")
            null
        }
    }
}

/**
 * [AssertionReportingHook] implementation that captures screenshots on failure.
 */
class UiAutomatorAssertionReporter : AssertionReportingHook {

    override fun assertionPassed(message: String) {
        // No-op for passing assertions.
    }

    override fun assertionFailed(message: String) {
        Logger.error("Assertion failed: $message")
    }

    override fun screenshotRequested(context: String) {
        ScreenshotCapture.capture("failure_$context")
    }
}
