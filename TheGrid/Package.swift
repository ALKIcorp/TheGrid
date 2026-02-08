// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TheGrid",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "TheGrid", targets: ["TheGrid"])
    ],
    dependencies: [
    ],
    targets: [
        .executableTarget(
            name: "TheGrid",
            dependencies: []
        )
    ]
)
