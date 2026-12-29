import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val habilitarSmokeCi =
    project.findProperty("arestaSmokeCi")?.toString()?.toBoolean() == true

val permitirAssinaturaDebugSmoke =
    habilitarSmokeCi &&
        project.findProperty("allowDebugSignForCiSmoke")?.toString()?.toBoolean() == true

android {
    namespace = "com.arestaclimb.fixalog"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.arestaclimb.fixalog"
        minSdk = maxOf(26, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("boolean", "ARESTA_SMOKE_CI", habilitarSmokeCi.toString())
        manifestPlaceholders["usesCleartextTraffic"] = habilitarSmokeCi.toString()
    }

    signingConfigs {
        create("release") {
            val signKeyAlias = System.getenv("KEY_ALIAS") ?: keystoreProperties["keyAlias"] as String?
            val signKeyPassword = System.getenv("KEY_PASSWORD") ?: keystoreProperties["keyPassword"] as String?
            val signStoreFile = System.getenv("STORE_FILE")?.let { file(it) } ?: keystoreProperties["storeFile"]?.let { rootProject.file(it as String) }
            val signStorePassword = System.getenv("STORE_PASSWORD") ?: keystoreProperties["storePassword"] as String?

            keyAlias = signKeyAlias
            keyPassword = signKeyPassword
            storeFile = signStoreFile
            storePassword = signStorePassword
        }
    }

    buildTypes {
        release {
            val configAssinaturaRelease = signingConfigs.getByName("release")
            val possuiChaveReleaseCompleta =
                configAssinaturaRelease.storeFile != null &&
                configAssinaturaRelease.storeFile!!.exists() &&
                !configAssinaturaRelease.keyAlias.isNullOrBlank() &&
                !configAssinaturaRelease.keyPassword.isNullOrBlank() &&
                !configAssinaturaRelease.storePassword.isNullOrBlank()
            signingConfig = if (!possuiChaveReleaseCompleta && permitirAssinaturaDebugSmoke) {
                signingConfigs.getByName("debug")
            } else {
                configAssinaturaRelease
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.credentials:credentials:1.3.0")
    implementation("androidx.credentials:credentials-play-services-auth:1.3.0")
    implementation("com.google.android.libraries.identity.googleid:googleid:1.1.1")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.7")
}

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}
