plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.torrentflow"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlin {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID.
        applicationId = "com.example.torrentflow"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 28
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        ndk {
            abiFilters += listOf("arm64-v8a")
        }
        externalNativeBuild {
            cmake {
                arguments += listOf(
                    "-DCMAKE_PROJECT_TOP_LEVEL_INCLUDES=D:/Development/vcpkg/scripts/buildsystems/vcpkg.cmake",
                    "-DVCPKG_TARGET_TRIPLET=arm64-android",
                    "-DVCPKG_ROOT=D:/Development/vcpkg",
                    "-DLibtorrentRasterbar_DIR=D:/Development/vcpkg/installed/arm64-android/share/LibtorrentRasterbar",
                    "-DOPENSSL_ROOT_DIR=D:/Development/vcpkg/installed/arm64-android",
                    "-DOPENSSL_INCLUDE_DIR=D:/Development/vcpkg/installed/arm64-android/include",
                    "-DOPENSSL_SSL_LIBRARY=D:/Development/vcpkg/installed/arm64-android/lib/libssl.a",
                    "-DOPENSSL_CRYPTO_LIBRARY=D:/Development/vcpkg/installed/arm64-android/lib/libcrypto.a",
                    "-DBoost_INCLUDE_DIR=D:/Development/vcpkg/installed/arm64-android/include"
                )
                abiFilters("arm64-v8a") 
            }
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
            version = "3.22.1"
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.documentfile:documentfile:1.0.1")
}