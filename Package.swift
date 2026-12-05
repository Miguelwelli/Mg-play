// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "MgPlay",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        // An xtool project should contain exactly one library product, representing the main app.
        .library(
            name: "MgPlay",
            targets: ["MgPlay"]
        ),
    ],
    targets: [
        .target(
            name: "MgPlay",
            path: "MGPlay",
            exclude: ["Assets.xcassets"]
        ),
    ]
)
