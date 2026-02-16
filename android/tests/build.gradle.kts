// build.gradle.kts - Test Module
//
// Android instrumentation test module.
// Depends on Feature (Robots) and TestSupport (builders, tags).
// Does NOT depend on Core or Platform directly—those are transitive.

plugins {
    id("com.android.test")
    kotlin("android")
}

android {
    namespace = "com.enterprise.testing.tests"
    compileSdk = 34
    targetProjectPath = ":feature"  // The module under test

    defaultConfig {
        minSdk = 24
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"

        // Pass environment config to instrumentation.
        testInstrumentationRunnerArguments["TEST_ENVIRONMENT"] =
            project.findProperty("testEnvironment")?.toString() ?: "staging"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation(project(":feature"))
    implementation(project(":platform"))
    implementation(project(":testsupport"))
    implementation("androidx.test.ext:junit:1.1.5")
    implementation("androidx.test:runner:1.5.2")
    implementation("junit:junit:4.13.2")
}
