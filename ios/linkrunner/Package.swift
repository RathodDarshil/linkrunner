// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "linkrunner",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "linkrunner", targets: ["linkrunner"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/linkrunner-labs/linkrunner-ios.git", exact: "5.3.2")
    ],
    targets: [
        .target(
            name: "linkrunner",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "LinkrunnerKit", package: "linkrunner-ios")
            ]
        )
    ]
)
