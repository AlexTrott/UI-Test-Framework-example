// build.gradle.kts - Platform Adapter Module
//
// Bridges Core abstractions to Android UIAutomator.
// This is the ONLY module that depends on UIAutomator.

plugins {
    id("com.android.library")
    kotlin("android")
}

android {
    namespace = "com.enterprise.testing.platform"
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
    implementation(project(":core"))
    implementation("androidx.test.uiautomator:uiautomator:2.3.0")
    implementation("androidx.test.ext:junit:1.1.5")
    implementation("androidx.test:runner:1.5.2")
}
