// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "PostgresPicker",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "PostgresPickerCore"),
        .executableTarget(name: "PostgresPicker", dependencies: ["PostgresPickerCore"]),
        .testTarget(name: "PostgresPickerCoreTests", dependencies: ["PostgresPickerCore"]),
    ]
)
