// build.gradle.kts - Testing Support Module

plugins {
    id("com.android.library")
    kotlin("android")
}

android {
    namespace = "com.enterprise.testing.support"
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
}
