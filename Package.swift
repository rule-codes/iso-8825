// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iso-8825",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ISO 8825", targets: ["ISO 8825"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8824", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "ISO 8825",
            dependencies: [
                .product(name: "ISO", package: "iso"),
                .product(name: "ISO 8824", package: "iso-8824"),
                .product(name: "Byte", package: "byte"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
            ]
        ),
        .testTarget(
            name: "ISO 8825 Tests",
            dependencies: [
                .target(name: "ISO 8825"),
                .product(name: "ISO 8824", package: "iso-8824"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
