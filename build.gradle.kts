import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    kotlin("jvm") version "2.5.0"
    application
    id("com.gradleup.shadow") version "9.6.1"
}

group = "com.github.golubevda"
version = "3.0-SNAPSHOT"

repositories {
    mavenCentral()
}

dependencies {
    implementation("net.sf.saxon:Saxon-HE:13.1")
    implementation("com.beust:jcommander:1.82")

    testImplementation(platform("org.junit:junit-bom:6.1.3"))
    testImplementation("org.junit.jupiter:junit-jupiter")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

java {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17

    toolchain {
        languageVersion = JavaLanguageVersion.of(25)
    }
}

kotlin {
    jvmToolchain(25)

    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

application {
    mainClass.set("com.github.golubevda.gpx2kml.Application")
}

tasks.test {
    useJUnitPlatform()
}

tasks.jar {
    archiveClassifier.set("plain")
}

tasks.shadowJar {
    archiveBaseName.set("gpx2kml")
    archiveClassifier.set("")
    archiveVersion.set(project.version.toString())

    manifest {
        attributes("Main-Class" to "com.github.golubevda.gpx2kml.Application")
    }

    exclude("META-INF/*")
}

tasks.build {
    dependsOn(tasks.shadowJar)
}
