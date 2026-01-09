// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AnimationExamples",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "AnimationExamplesViews", targets: ["AnimationExamplesViews"]),
        .library(name: "AnimationExamples", targets: ["AnimationExamples"])
    ],
    dependencies: [
        // Add client dependencies as needed
        // .package(path: "../../Clients/Logger"),
        .package(path: "../../Utilities/ModularNavigation"),
        .package(path: "../../Utilities/ModularDependencyContainer"),
        .package(path: "../../Utilities/UIComponents"),
        .package(path: "../../Utilities/AnimationComposer"),
    ],
    targets: [
        .target(
            name: "AnimationExamplesViews",
            dependencies: [
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "UIComponents", package: "UIComponents"),
                .product(name: "AnimationComposer", package: "AnimationComposer"),
            ]
        ),
        .target(
            name: "AnimationExamples",
            dependencies: [
                .target(name: "AnimationExamplesViews"),
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "ModularDependencyContainer", package: "ModularDependencyContainer"),
                .product(name: "AnimationComposer", package: "AnimationComposer"),
            ]
        )
    ]
)
