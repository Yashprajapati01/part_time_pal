plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties

// Load local.properties file
val localProperties = run {
    val properties = Properties()
    val localPropertiesFile = file("../local.properties")
    if (localPropertiesFile.exists()) {
        localPropertiesFile.inputStream().use { properties.load(it) }
    }
    properties
}

android {
    namespace = "com.example.part_time_pal_2"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.part_time_pal_2"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Get Google Maps API key from local.properties
        // If not found, use empty string (will cause Maps to not work, but build will succeed)
        val googleMapsApiKey = localProperties.getProperty("GOOGLE_MAPS_API_KEY") 
            ?: System.getenv("GOOGLE_MAPS_API_KEY")
            ?: ""
        
        if (googleMapsApiKey.isEmpty()) {
            println("WARNING: GOOGLE_MAPS_API_KEY not found in local.properties or environment variables!")
            println("Google Maps will not work. Please add GOOGLE_MAPS_API_KEY to android/local.properties")
        }
        
        // Inject API key into AndroidManifest.xml using manifestPlaceholders
        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] = googleMapsApiKey
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
