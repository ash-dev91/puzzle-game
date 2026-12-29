import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Every file that leaves for players needs a private key: the one for Google
// Play, see app/tool/build_for_play.sh, and the one for the Releases page, see
// .github/workflows/checks.yml. Both name their key in key.properties.
val signPrivately = providers.gradleProperty("signPrivately").isPresent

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
        // It can't change after the first release on Google Play.
        applicationId = "com.braincrown.brain_crown"
        // Android 11.
        minSdk = 30
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        // Players see 1.0 where pubspec.yaml has to say 1.0.0.
        versionName = flutter.versionName.removeSuffix(".0")
    }

    signingConfigs {
        // Not a secret, so anyone can sign with it. Only for builds that stay
        // with a developer or on a virtual phone. A private key must never be
        // in the repository.
        create("testing") {
            storeFile = file("testing.keystore")
            storePassword = "android"
            keyAlias = "testing"
            keyPassword = "android"
        }
        if (signPrivately) {
            create("private") {
                val key = Properties()
                rootProject.file("key.properties").inputStream().use(key::load)
                storeFile = file(key.getProperty("storeFile"))
                storePassword = key.getProperty("storePassword")
                keyAlias = key.getProperty("keyAlias")
                keyPassword = key.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("testing")
        }
        release {
            signingConfig =
                signingConfigs.getByName(if (signPrivately) "private" else "testing")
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
