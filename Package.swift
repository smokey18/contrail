// swift-tools-version: 6.2
import PackageDescription

let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "Contrail",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Contrail", swiftSettings: settings),
        .testTarget(name: "ContrailTests", dependencies: ["Contrail"], swiftSettings: settings),
    ]
)
