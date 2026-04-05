allprojects {
    repositories {
        google()
        mavenCentral() // Đảm bảo dòng này đúng chính tả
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

    // Sửa lỗi Namespace cho Gradle 8.0+
    afterEvaluate {
        val android = extensions.findByName("android")
        if (android != null && android is com.android.build.gradle.BaseExtension) {
            if (android.namespace == null) {
                // Sử dụng tên project làm namespace thay thế nếu bị thiếu
                android.namespace = "com.iot.smart_home.${project.name.replace("-", "_")}"
            }
        }
    }
}


tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}