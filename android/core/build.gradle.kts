// build.gradle.kts - Core Module
//
// Pure Kotlin module. ZERO Android framework dependencies.
// Contains all platform-agnostic abstractions.

plugins {
    id("com.android.library")
    kotlin("android")
}

android {
    namespace = "com.enterprise.testing.core"
    compileSdk = 34

    defaultConfig {
        minSdk = 24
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
    // Core has NO external dependencies by design.
    // It depends only on kotlin-stdlib (implicit).
}
