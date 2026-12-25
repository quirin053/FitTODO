plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.fittodo"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "app.fittodo"
        // Health Connect
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["scheme"] = "fittodo"
        manifestPlaceholders["suffix"] = ""
    }

    buildTypes {
        // An app of its own for development, next to the one with real data.
        // Its scheme is the one of appScheme in system.dart.
        configureEach {
            if (name != "release") {
                applicationIdSuffix = ".dev"
                manifestPlaceholders["scheme"] = "fittodo-dev"
                manifestPlaceholders["suffix"] = " Dev"
                sourceSets.getByName(name).res.srcDir("src/dev/res")
            }
        }
        release {
            // Private app, installed directly: the debug key is enough.
            signingConfig = signingConfigs.getByName("debug")
            // Shrinking removes what is only looked up by name, such as the
            // notification icon.
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.core:core-remoteviews:1.1.0")
    implementation("androidx.work:work-runtime:2.11.2")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
