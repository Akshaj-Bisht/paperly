// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PaperlyCore",
    platforms: [.macOS(.v14), .iOS(.v18)],
    targets: [
        .target(name: "PaperlyCore"),
        .testTarget(name: "PaperlyCoreTests", dependencies: ["PaperlyCore"])
    ]
)
