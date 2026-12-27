import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingFile = file(
    System.getenv("STILL_SUDOKU_SIGNING_FILE")
        ?: "${System.getProperty("user.home")}/.android/still-sudoku/key.properties"
)
val signing = Properties()
if (signingFile.isFile) {
    signingFile.inputStream().use { signing.load(it) }
} else if (gradle.startParameter.taskNames.any { it.contains("Release", true) }) {
    throw GradleException("Missing private Still Sudoku key.properties. See docs/HANDOFF.md.")
}

android {
    namespace = "io.github.ccs96307.stillsudoku"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.ccs96307.stillsudoku"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("distribution") {
            if (signingFile.isFile) {
                storeFile = file(signing.getProperty("storeFile"))
                storePassword = signing.getProperty("storePassword")
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("distribution")
        }
    }
}

// Keep the original development app and its local saves separate. A debug
// install must never try to uninstall a production app signed by another key.
androidComponents {
    // sqflite uses Android's platform SQLite. The separate SQLite FFI
    // dependency belongs to host tests only; stale native test outputs must
    // not be packaged by a later release build in the same directory.
    onVariants(selector().withBuildType("release")) {
        it.packaging.jniLibs.excludes.add("**/libsqlite3.so")
    }
    onVariants(selector().withBuildType("debug")) {
        it.applicationId.set("com.example.still_sudoku")
    }
    onVariants(selector().withBuildType("profile")) {
        it.applicationId.set("com.example.still_sudoku.profile")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
