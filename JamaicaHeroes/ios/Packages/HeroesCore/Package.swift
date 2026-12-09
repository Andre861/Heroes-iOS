// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HeroesCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "HeroesCore", targets: ["HeroesCore"])
    ],
    dependencies: [],
    targets: [
        .target(name: "HeroesCore", dependencies: []),
        .testTarget(name: "HeroesCoreTests", dependencies: ["HeroesCore"])
    ]
)
