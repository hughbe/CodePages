// swift-tools-version:5.9
// Swift 5.9 and 5.10 build with this manifest. Swift 6 and later use Package@swift-6.0.swift, which is the same but
// builds in the Swift 6 language mode: keep the two in step.

import PackageDescription

let package = Package(
    name: "CodePages",
    products: [
        .library(name: "CodePages", targets: ["CodePages"]),
    ],
    targets: [
        .target(name: "CodePages"),
        .testTarget(name: "CodePagesTests", dependencies: ["CodePages"]),
    ]
)
