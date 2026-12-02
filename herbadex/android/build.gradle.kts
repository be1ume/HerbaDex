allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// tflite_flutter compiles its Java code for Java 11 but leaves Kotlin on the Gradle JDK (25),
// which Gradle rejects. Pin that plugin's Kotlin target to 11 as well.
subprojects {
    if (name == "tflite_flutter") {
        tasks.configureEach {
            if (name.startsWith("compile") && name.endsWith("Kotlin")) {
                val options = javaClass.getMethod("getCompilerOptions").invoke(this)
                @Suppress("UNCHECKED_CAST")
                val jvmTarget = options.javaClass.getMethod("getJvmTarget").invoke(options) as Property<Any>
                val targets = Class.forName("org.jetbrains.kotlin.gradle.dsl.JvmTarget", true, javaClass.classLoader)
                jvmTarget.set(targets.enumConstants.first { (it as Enum<*>).name == "JVM_11" })
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
