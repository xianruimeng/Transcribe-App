// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TranscribeApp",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "TranscribeApp", targets: ["TranscribeApp"])
    ],
    dependencies: [
        .package(url: "https://github.com/argmaxinc/WhisperKit.git", from: "0.9.0")
    ],
    targets: [
        .executableTarget(
            name: "TranscribeApp",
            dependencies: [
                "WhisperKit"
            ],
            path: "Sources/TranscribeApp"
        )
    ]
)