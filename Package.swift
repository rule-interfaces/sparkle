// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sparkle",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Sparkle", targets: ["Sparkle"]),
        .library(name: "Sparkle Release", targets: ["Sparkle Release"]),
    ],
    traits: [
        .trait(name: "Release", description: "Sparkle Release: the answer to the feed contract of rule-codes/release, over sign_update")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/rss", branch: "main", traits: ["W3CXML"]),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/version", branch: "main", traits: ["Parser"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3987", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/release", branch: "main", traits: ["App"]),
        .package(url: "https://github.com/rule-codes/process", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Sparkle",
            dependencies: [
                .product(name: "RSS", package: "rss"),
                .product(name: "RSS XML", package: "rss"),
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "Time", package: "time"),
                .product(name: "Version", package: "version"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 3987", package: "ietf-rfc-3987"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Sparkle Release",
            dependencies: [
                .target(name: "Sparkle"),
                .product(name: "W3C XML", package: "w3c-xml", condition: .when(traits: ["Release"])),
                .product(name: "Release App", package: "release", condition: .when(traits: ["Release"])),
                .product(name: "Process", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Process Interface", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Release"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Release"])),
            ]
        ),
        .testTarget(
            name: "Sparkle Tests",
            dependencies: [
                .target(name: "Sparkle"),
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
            ]
        ),
        .testTarget(
            name: "Sparkle Release Tests",
            dependencies: [
                .target(name: "Sparkle"),
                .target(name: "Sparkle Release"),
                .product(name: "Path", package: "path", condition: .when(traits: ["Release"])),
                .product(name: "Release App", package: "release", condition: .when(traits: ["Release"])),
                .product(name: "Process", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Process Interface", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Release"])),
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
