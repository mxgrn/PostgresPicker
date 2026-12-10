// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "PGSwitch",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "PGSwitchCore"),
        .executableTarget(name: "PGSwitch", dependencies: ["PGSwitchCore"]),
        .testTarget(name: "PGSwitchCoreTests", dependencies: ["PGSwitchCore"]),
    ]
)
