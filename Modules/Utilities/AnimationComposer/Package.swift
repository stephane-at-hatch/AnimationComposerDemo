// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AnimationComposer",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "AnimationComposer", targets: ["AnimationComposer"])
    ],
    dependencies: [
        // Add dependencies if needed
    ],
    targets: [
        .target(
            name: "AnimationComposer",
            dependencies: []
        )
    ]
)
