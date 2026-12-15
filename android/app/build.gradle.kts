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
        try {
            val iconFile = rootProject.file("../assets/icon.b64")
            if (iconFile.exists()) {
                val bytes = java.util.Base64.getMimeDecoder().decode(iconFile.readText())
                val src = javax.imageio.ImageIO.read(bytes.inputStream())
                if (src != null) {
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
                    file("src/main/res/mipmap-anydpi-v26/ic_launcher.xml").delete()
                }
            }
        } catch (e: Exception) {
            println("Launcher icon generation skipped: " + e.message)
        }
    }
}
tasks.matching { it.name == "preBuild" || it.name.startsWith("merge") && it.name.endsWith("Resources") }.configureEach { dependsOn("generateLauncherIcons") }
