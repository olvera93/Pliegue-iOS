// swift-tools-version: 5.9
import PackageDescription

// Reglas de Pliegue en Swift puro, sin UIKit ni SwiftUI. Las pruebas se ejecutan con `swift test`.
let package = Package(
    name: "PliegueCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "PliegueCore", targets: ["PliegueCore"]),
    ],
    targets: [
        .target(name: "PliegueCore"),
        .testTarget(name: "PliegueCoreTests", dependencies: ["PliegueCore"]),
    ]
)
