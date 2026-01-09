// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ListCoordinator",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ListCoordinatorViews", targets: ["ListCoordinatorViews"]),
        .library(name: "ListCoordinator", targets: ["ListCoordinator"])
    ],
    dependencies: [
        .package(path: "../../Utilities/ModularNavigation"),
        .package(path: "../../Utilities/ModularDependencyContainer"),
        .package(path: "../../Utilities/UIComponents"),

        // Screens
        .package(path: "../../Screens/BouncyVStack"),
        .package(path: "../../Screens/ProgressIndicators"),
        .package(path: "../../Screens/AnimationExamples"),
    ],
    targets: [
        .target(
            name: "ListCoordinatorViews",
            dependencies: [
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "UIComponents", package: "UIComponents")
            ]
        ),
        .target(
            name: "ListCoordinator",
            dependencies: [
                .target(name: "ListCoordinatorViews"),
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "ModularDependencyContainer", package: "ModularDependencyContainer"),

                // Screens
                .product(name: "BouncyVStack", package: "BouncyVStack"),
                .product(name: "ProgressIndicators", package: "ProgressIndicators"),
                .product(name: "AnimationExamples", package: "AnimationExamples"),
            ]
        )
    ]
)
