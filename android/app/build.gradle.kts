plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

android {

    namespace = "com.example.kscos"

    compileSdk = flutter.compileSdkVersion

    ndkVersion = flutter.ndkVersion


    compileOptions {

        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17

        // Required for flutter_local_notifications
        isCoreLibraryDesugaringEnabled = true
    }


    kotlinOptions {
        jvmTarget = "17"
    }


    defaultConfig {

        applicationId = "com.example.kscos"

        minSdk = flutter.minSdkVersion

        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode

        versionName = flutter.versionName

    }


    buildTypes {

        release {

            // Temporary debug signing
            signingConfig = signingConfigs.getByName("debug")

        }

    }
}


dependencies {

    // Required for Java 8+ API support
    coreLibraryDesugaring(
        "com.android.tools:desugar_jdk_libs:2.1.4"
    )

}


flutter {

    source = "../.."

}

tasks.register("prepareKotlinBuildScriptModel") {}