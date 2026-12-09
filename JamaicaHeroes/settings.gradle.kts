pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "JamaicaHeroes"

include(":app")
include(":core")
include(":shared")
include(":feature:hero_list")
include(":feature:story_player")
include(":feature:rewards")
include(":feature:settings")
