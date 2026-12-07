// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Kalibrata",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "Kalibrata", targets: ["Kalibrata"])],
    targets: [
        .executableTarget(name: "Kalibrata"),
        .testTarget(name: "KalibrataTests", dependencies: ["Kalibrata"])
    ]
)
