// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TaskFlow",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "TaskFlow", targets: ["TaskFlow"])
    ],
    targets: [
        .executableTarget(
            name: "TaskFlow",
            path: "Sources/TaskFlow"
        )
    ]
)
