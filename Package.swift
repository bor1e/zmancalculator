// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ZmanCalculator",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .watchOS(.v9),
        .tvOS(.v16),
    ],
    products: [
        .library(
            name: "ZmanCalculator",
            targets: ["ZmanCalculator"]
        ),
    ],
    targets: [
        .target(
            name: "ZmanCalculator",
            path: "Sources/ZmanCalculator"
        ),
        .testTarget(
            name: "ZmanCalculatorTests",
            dependencies: ["ZmanCalculator"],
            path: "tests/ZmanCalculatorTests"
        ),
    ]
)
