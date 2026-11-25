plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.autoflex.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.autoflex.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appName"] = "AutoFlex"
    }

    val isSplitPerAbi = project.findProperty("split-per-abi")?.toString()?.toBoolean() == true
    if (isSplitPerAbi) {
        splits {
            abi {
                isEnable = true
                isUniversalApk = true
            }
        }
    }

    val envKeystorePath = System.getenv("KEYSTORE_PATH")?.takeIf { it.isNotBlank() }

    signingConfigs {
        if (envKeystorePath != null) {
            val keystoreFile = file(envKeystorePath)
            val envKeystorePassword = System.getenv("KEYSTORE_PASSWORD")?.takeIf { it.isNotBlank() }
            val envKeyAlias = System.getenv("KEY_ALIAS")?.takeIf { it.isNotBlank() }
            val envKeyPassword = System.getenv("KEY_PASSWORD")?.takeIf { it.isNotBlank() }

            if (!keystoreFile.exists()) {
                error("KEYSTORE_PATH points to a missing file: ${keystoreFile.absolutePath}")
            }
            if (envKeystorePassword == null || envKeyAlias == null || envKeyPassword == null) {
                error(
                    "KEYSTORE_PATH is set, but KEYSTORE_PASSWORD, KEY_ALIAS, and KEY_PASSWORD " +
                        "must all be non-blank."
                )
            }

            create("release") {
                storeFile = keystoreFile
                storePassword = envKeystorePassword
                keyAlias = envKeyAlias
                keyPassword = envKeyPassword
            }
        }
    }

    buildTypes {
        getByName("debug") {
            applicationIdSuffix = ".debug"
            manifestPlaceholders["appName"] = "AutoFlex (Debug)"
        }
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
