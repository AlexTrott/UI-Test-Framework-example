// UiAutomatorTestIntegration.kt
// Platform Adapter Module - Test Bootstrap
//
// Provides a base test class that wires up the entire framework:
//   - Registers the UiAutomatorElementProvider
//   - Registers the UiAutomatorGestureProvider
//   - Configures the screenshot capture
//   - Integrates with JUnit 4 (standard for Android instrumentation tests)
//
// All test classes should inherit from `BaseUITest` instead of raw JUnit.

package com.enterprise.testing.platform

import android.os.Environment
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.uiautomator.UiDevice
import com.enterprise.testing.core.config.FrameworkConfiguration
import com.enterprise.testing.core.element.ElementProviderRegistry
import com.enterprise.testing.core.gesture.GestureProviderRegistry
import com.enterprise.testing.core.logging.Logger
import com.enterprise.testing.platform.element.UiAutomatorElementProvider
import com.enterprise.testing.platform.gesture.UiAutomatorGestureProvider
import com.enterprise.testing.platform.screen.ScreenshotCapture
import com.enterprise.testing.platform.screen.UiAutomatorAssertionReporter
import org.junit.After
import org.junit.Before
import org.junit.runner.RunWith
import java.io.File

/**
 * Base class for all Android UI tests.
 *
 * Subclass this in your test target:
 *
 *   class LoginTests : BaseUITest() {
 *       @Test
 *       fun testSuccessfulLogin() {
 *           LoginRobot()
 *               .enterUsername("user@example.com")
 *               .enterPassword("password123")
 *               .tapLogin()
 *               .assertLoginSuccessful()
 *       }
 *   }
 */
@RunWith(AndroidJUnit4::class)
abstract class BaseUITest {

    lateinit var device: UiDevice
        private set

    @Before
    open fun setUp() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        device = UiDevice.getInstance(instrumentation)

        // Register platform providers.
        ElementProviderRegistry.register(UiAutomatorElementProvider(device))
        GestureProviderRegistry.register(UiAutomatorGestureProvider(device))

        // Screenshot output directory.
        val screenshotDir = File(
            Environment.getExternalStorageDirectory(),
            "test-screenshots"
        ).apply { mkdirs() }
        ScreenshotCapture.initialize(device, screenshotDir)

        // Launch the app under test.
        launchApp()

        Logger.info("===== Test started: ${this::class.simpleName} =====")
    }

    @After
    open fun tearDown() {
        Logger.info("===== Test finished: ${this::class.simpleName} =====")

        if (FrameworkConfiguration.screenshotOnFailure) {
            ScreenshotCapture.capture("test_end_${this::class.simpleName}")
        }
    }

    /**
     * Override to customize app launch behavior.
     * Default implementation launches the target package.
     */
    open fun launchApp() {
        val targetPackage = InstrumentationRegistry.getInstrumentation()
            .targetContext.packageName
        val context = InstrumentationRegistry.getInstrumentation().context
        val launchIntent = context.packageManager.getLaunchIntentForPackage(targetPackage)

        if (launchIntent != null) {
            launchIntent.addFlags(android.content.Intent.FLAG_ACTIVITY_CLEAR_TASK)
            context.startActivity(launchIntent)
            device.waitForIdle()
        } else {
            Logger.warning("No launch intent found for package: $targetPackage")
        }
    }
}
