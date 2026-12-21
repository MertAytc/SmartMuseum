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
    // CMake may lose Unicode characters in the parent OneDrive path on Windows.
    if (project.name == "jni" && rootDir.absolutePath.any { it.code > 127 }) {
        val unique = rootDir.absolutePath.hashCode().toUInt().toString(16)
        project.layout.buildDirectory.set(file(System.getProperty("java.io.tmpdir")).resolve("smartmuseum-$unique/jni"))
    } else {
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
