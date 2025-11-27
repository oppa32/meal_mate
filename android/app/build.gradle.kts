plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.meal_mate"
    compileSdk = flutter.compileSdkVersion
    
    // FIX 1: Force specific NDK version to avoid conflicts
    ndkVersion = "27.0.12077973"

    compileOptions {
        // FIX 2: Correct Kotlin DSL Syntax for Desugaring
        isCoreLibraryDesugaringEnabled = true
        
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.meal_mate"
        
        // FIX 3: Notifications usually require Min SDK 21
        minSdk = 21 
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Signing with debug keys for now so it builds easily
            signingConfig = signingConfigs.getByName("debug")
            
            // Optional: Shrink resources for smaller APK
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

// FIX 4: Add the Missing Dependencies Block
dependencies {
    // Required for Notification Desugaring to work
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}