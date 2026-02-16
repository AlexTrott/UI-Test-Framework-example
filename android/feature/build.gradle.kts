// build.gradle.kts - Feature Module
//
// Contains app-specific Robots and Screens.
// Robots are public; Screens are internal.

plugins {
    id("com.android.library")
    kotlin("android")
}

android {
    namespace = "com.enterprise.testing.feature"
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
    implementation(project(":platform"))
}
