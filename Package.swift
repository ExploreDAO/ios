// swift-tools-version: 5.9
import PackageDescription

// Build exactly the same Foundation-only domain code as the iOS target.
let package = Package(
    name: "ExplorePassport",
    targets: [
        .target(name: "Passport", path: "ExploreDAO/ExploreDAO/Passport"),
        .testTarget(name: "PassportTests", dependencies: ["Passport"], path: "Tests")
    ]
)
