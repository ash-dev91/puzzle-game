plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.braincrown.brain_crown"
    // The reminders need this one, which is newer than Flutter's own.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // The reminders need it for their dates.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // A placeholder until the game has its final name. It can't change after
        // the first release on Google Play.
        applicationId = "com.braincrown.brain_crown"
        // Android 11.
        minSdk = 30
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Not a secret. One shared key lets each test build install over the
        // last one and keep its progress. The Google Play key must never be in
        // the repository.
        create("testing") {
            storeFile = file("testing.keystore")
            storePassword = "android"
            keyAlias = "testing"
            keyPassword = "android"
        }
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("testing")
        }
        release {
            signingConfig = signingConfigs.getByName("testing")
        }
    }

    // Compressed native code makes a smaller file to send to a phone.
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
