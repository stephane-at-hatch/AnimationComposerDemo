// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "BouncyVStack",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "BouncyVStackViews", targets: ["BouncyVStackViews"]),
        .library(name: "BouncyVStack", targets: ["BouncyVStack"])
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
            name: "BouncyVStackViews",
            dependencies: [
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "UIComponents", package: "UIComponents"),
            ]
        ),
        .target(
            name: "BouncyVStack",
            dependencies: [
                .target(name: "BouncyVStackViews"),
                .product(name: "ModularNavigation", package: "ModularNavigation"),
                .product(name: "ModularDependencyContainer", package: "ModularDependencyContainer"),
            ]
        )
    ]
)
