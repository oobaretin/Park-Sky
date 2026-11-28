// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ParkSkyCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "ParkSkyCore", targets: ["ParkSkyCore"])
    ],
    targets: [
        .target(name: "ParkSkyCore"),
        .testTarget(
            name: "ParkSkyCoreTests",
            dependencies: ["ParkSkyCore"]
        )
    ]
)