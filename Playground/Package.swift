// swift-tools-version: 6.0
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Paperly",
    platforms: [.iOS("18.0")],
    products: [
        .iOSApplication(
            name: "Paperly",
            targets: ["AppModule"],
            bundleIdentifier: "me.akshajbisht.paperly.playground",
            displayVersion: "0.1.1",
            bundleVersion: "2",
            appIcon: .placeholder(icon: .pencil),
            accentColor: .presetColor(.green),
            supportedDeviceFamilies: [.pad],
            supportedInterfaceOrientations: [
                .portrait, .landscapeRight, .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [.executableTarget(name: "AppModule", path: ".")]
)
