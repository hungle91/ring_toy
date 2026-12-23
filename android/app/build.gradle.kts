plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.xocami.ringtoy"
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
        applicationId = "com.xocami.ringtoy"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // The test ids of Google, which debug and profile builds keep.
        manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
        resValue("string", "admob_banner_unit", "ca-app-pub-3940256099942544/6300978111")
        resValue("string", "admob_interstitial_unit", "ca-app-pub-3940256099942544/1033173712")
    }

    buildTypes {
        release {
            // The real ids of docs/admob-ids.md.
            manifestPlaceholders["admobAppId"] = "ca-app-pub-6788084596628041~6286272248"
            resValue("string", "admob_banner_unit", "ca-app-pub-6788084596628041/7268181425")
            resValue("string", "admob_interstitial_unit", "ca-app-pub-6788084596628041/3052595086")
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
