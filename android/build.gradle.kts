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
    
    // Fix namespace for library modules that don't have it
    afterEvaluate {
        extensions.findByName("android")?.let { androidExt ->
            if (androidExt.javaClass.name.contains("LibraryExtension")) {
                try {
                    val namespaceField = androidExt.javaClass.getDeclaredMethod("getNamespace")
                    val currentNamespace = namespaceField.invoke(androidExt)
                    
                    if (currentNamespace == null) {
                        val setNamespaceMethod = androidExt.javaClass.getDeclaredMethod("setNamespace", String::class.java)
                        setNamespaceMethod.invoke(androidExt, "com.proyecto.plantas.${project.name.replace("-", "")}")
                    }
                } catch (e: Exception) {
                    // Silently skip if reflection fails
                }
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
