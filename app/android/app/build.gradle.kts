import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (ADR 0009). The key and its password live outside the
// repo, in D:\TanCare_app\secrets by default; TANCARE_SIGNING_PROPERTIES
// can point elsewhere. Without them a release build fails instead of
// quietly using the debug key, which would break later updates.
val signingFile = System.getenv("TANCARE_SIGNING_PROPERTIES")
    ?: System.getenv("PET_APP_ROOT")?.let { "$it/secrets/key.properties" }
val signing = signingFile?.let { file(it) }?.takeIf { it.exists() }?.let { f ->
    Properties().apply { f.inputStream().use { load(it) } }
}
val buildingRelease = gradle.startParameter.taskNames.any { it.contains("Release") }
if (buildingRelease && signing == null) {
    throw GradleException(
        "Release signing key not found. Run scripts/env.ps1 and see D:/TanCare_app/secrets/README.txt.",
    )
}

android {
    namespace = "io.github.weicheng28.tancare"
    // flutter_local_notifications 23 and androidx.core 1.19 need API 37 to compile.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs core library desugaring (check-in reminders).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.weicheng28.tancare"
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
    }

    // Release lint ("lintVital") crashes on JDK 17 while analysing plugin
    // Java code (it calls the Java 21 List.removeLast). It only checks
    // third-party plugins here; our Dart code is checked by flutter analyze
    // (ADR 0009). Revisit when the toolchain moves to JDK 21.
    lint {
        checkReleaseBuilds = false
    }

    signingConfigs {
        if (signing != null) {
            create("release") {
                storeFile = file(signing.getProperty("storeFile"))
                storePassword = signing.getProperty("storePassword")
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        // The internal build carries draft clinical content (S6), so it
        // installs next to the test build under its own ID and name.
        debug {
            applicationIdSuffix = ".internal"
            versionNameSuffix = "-internal"
        }
        release {
            signingConfig = signingConfigs.findByName("release")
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
