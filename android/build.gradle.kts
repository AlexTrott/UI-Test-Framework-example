// build.gradle.kts - Root Android project
//
// Multi-module Gradle build for the Enterprise UI Testing Framework.
// Module dependency graph:
//
//   tests → feature → core
//                   → platform → core
//   testsupport → core

plugins {
    id("com.android.library") version "8.2.0" apply false
    id("com.android.test") version "8.2.0" apply false
    kotlin("android") version "1.9.21" apply false
}

allprojects {
    group = "com.enterprise.testing"
    version = "1.0.0"
}
