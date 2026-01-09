// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ProgressIndicators",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ProgressIndicatorsViews", targets: ["ProgressIndicatorsViews"]),
        .library(name: "ProgressIndicators", targets: ["ProgressIndicators"])
    ],
    dependencies: [
        // Add client dependencies as needed
        // .package(path: "../../Clients/Logger"),
        .package(path: "../../Utilities/ModularNavigation"),
        .package(path: "../../Utilities/ModularDependencyContainer"),
        .package(path: "../../Utilities/UIComponents"),
    ],
    targets: [
        .target(
            name: "ProgressIndicatorsViews",
            dependencies: [
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "UIComponents", package: "UIComponents"),
            ]
        ),
        .target(
            name: "ProgressIndicators",
            dependencies: [
                .target(name: "ProgressIndicatorsViews"),
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "ModularDependencyContainer", package: "ModularDependencyContainer"),
            ]
        )
    ]
)
