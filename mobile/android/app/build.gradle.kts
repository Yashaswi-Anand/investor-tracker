import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing. key.properties is never committed; see mobile/README.md.
// Without it a release build falls back to the debug key, which is fine for
// a local test install and rejected by the Play Store — as it should be.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// The values from --dart-define-from-file, which Flutter hands to Gradle as
// base64 pairs. Used for the AdMob app id, which must be in the manifest.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.map { String(Base64.getDecoder().decode(it)) }
        ?.filter { "=" in it }
        ?.associate { it.substringBefore("=") to it.substringAfter("=") }
        ?: emptyMap()

android {
    namespace = "com.socialriser.investor"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        // The same id as the Play listing's current TWA, so this app ships
        // as an update to it rather than as a second app.
        applicationId = "com.socialriser.investor"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // The ad SDK stops the app at launch if this is missing, even with
        // ads off, so a build with no id carries Google's published sample
        // id. It shows and earns nothing: see lib/features/ads/ad_rules.dart.
        manifestPlaceholders["admobAppId"] =
            dartDefines["ADMOB_APP_ID"].orEmpty()
                .ifEmpty { "ca-app-pub-3940256099942544~3347511713" }

        // Crashlytics normally stops the app when its Gradle plugin has not
        // stamped a build id. That plugin needs google-services.json, which
        // this app does without (Firebase starts from Dart). Dart traces are
        // readable anyway: release builds are not obfuscated.
        resValue("bool", "com.crashlytics.RequireBuildId", "false")
    }

    // Each flavour installs side by side with the others, under its own
    // name, and is run with the matching defines:
    //   flutter run --flavor dev --dart-define-from-file=env/dev.json
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "IPO Investor Dev")
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            resValue("string", "app_name", "IPO Investor Beta")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "IPO Investor")
        }
    }

    signingConfigs {
        if (keystoreProperties.isNotEmpty()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystoreProperties.isNotEmpty()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
