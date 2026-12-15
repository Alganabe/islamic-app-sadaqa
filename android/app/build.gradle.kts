plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.alganabe.islamicappsadaqa"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.alganabe.islamicappsadaqa"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}


// Generate launcher icons from the bundled base64 icon (assets/icon.b64)
tasks.register("generateLauncherIcons") {
    doLast {
        val b64 = rootProject.file("../assets/icon.b64").readText().trim()
        val bytes = java.util.Base64.getDecoder().decode(b64)
        val src = javax.imageio.ImageIO.read(bytes.inputStream())
        val densities = mapOf("mdpi" to 48, "hdpi" to 72, "xhdpi" to 96, "xxhdpi" to 144, "xxxhdpi" to 192)
        for ((density, size) in densities) {
            val dir = file("src/main/res/mipmap-$density")
            dir.mkdirs()
            val img = java.awt.image.BufferedImage(size, size, java.awt.image.BufferedImage.TYPE_INT_RGB)
            val g = img.createGraphics()
            g.setRenderingHint(java.awt.RenderingHints.KEY_INTERPOLATION, java.awt.RenderingHints.VALUE_INTERPOLATION_BILINEAR)
            g.drawImage(src, 0, 0, size, size, null)
            g.dispose()
            javax.imageio.ImageIO.write(img, "png", java.io.File(dir, "ic_launcher.png"))
        }
    }
}
tasks.named("preBuild") { dependsOn("generateLauncherIcons") }
