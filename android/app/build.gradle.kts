import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing is read only from android/key.properties (see key.properties.example).
// Release builds never fall back to debug signing: if the configuration is missing or
// incomplete, any release task fails with an actionable error. Debug builds are unaffected.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

val requiredSigningKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val missingSigningKeys = requiredSigningKeys.filter {
    keystoreProperties.getProperty(it).isNullOrBlank()
}
// storeFile is resolved relative to the android/ directory (where key.properties lives).
val releaseStoreFile = keystoreProperties.getProperty("storeFile")
    ?.takeIf { it.isNotBlank() }
    ?.let { rootProject.file(it) }

val releaseSigningProblems = mutableListOf<String>()
if (!keystorePropertiesFile.exists()) {
    releaseSigningProblems += "File not found: ${keystorePropertiesFile.path}. " +
        "Copy android/key.properties.example to android/key.properties and fill in the values."
} else {
    if (missingSigningKeys.isNotEmpty()) {
        releaseSigningProblems += "Missing or empty properties in ${keystorePropertiesFile.path}: " +
            missingSigningKeys.joinToString(", ")
    }
    if (releaseStoreFile != null && !releaseStoreFile.exists()) {
        releaseSigningProblems += "Keystore file not found: ${releaseStoreFile.path} " +
            "(storeFile is resolved relative to the android/ directory)."
    }
}
val releaseSigningReady = releaseSigningProblems.isEmpty()

android {
    namespace = "com.suffaheducation.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"


    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.suffaheducation.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (releaseSigningReady) {
                storeFile = releaseStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Always the release config, never debug. If it is incomplete, the
            // task-graph check below stops the build before any release task runs.
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// Fail fast (before any task executes) when a release task of this module is requested
// without a complete release signing configuration. Debug/profile builds are not affected.
gradle.taskGraph.whenReady {
    val releaseTaskRequested = allTasks.any {
        it.project == project && it.name.contains("Release")
    }
    if (releaseTaskRequested && !releaseSigningReady) {
        throw GradleException(
            "Release signing is not configured; refusing to build a release " +
                "(debug signing is never used for release builds).\n" +
                releaseSigningProblems.joinToString("\n") { " - $it" } +
                "\nRequired properties in android/key.properties: " +
                requiredSigningKeys.joinToString(", ") +
                ". See android/key.properties.example."
        )
    }
}

flutter {
    source = "../.."
}
