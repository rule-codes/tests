// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "tests",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Tests Core", targets: ["Tests Core"]),
        .library(name: "Tests Snapshot", targets: ["Tests Snapshot"]),
        .library(name: "Tests Inline Snapshot", targets: ["Tests Inline Snapshot"]),
        .library(name: "Tests Performance", targets: ["Tests Performance"]),
        .library(name: "Tests Reporter", targets: ["Tests Reporter"]),
        .library(name: "Tests", targets: ["Tests"]),
        .library(name: "Tests Apple Testing Bridge", targets: ["Tests Apple Testing Bridge"]),
        .library(name: "Tests Test Support", targets: ["Tests Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/test",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/dependency",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/set",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/set-ordered",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tree-keyed",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/memory-mapping",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/console", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/file-system",
            branch: "main",
            traits: ["Threads"]
        ),
        .package(url: "https://github.com/rule-codes/threads", branch: "main"),
        .package(url: "https://github.com/rule-codes/io-kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/loader", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/issue-reporting",
            branch: "main",
            traits: ["AppleTesting"]
        ),
        .package(
            url: "https://github.com/rule-codes/sample",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/environment",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/witnesses", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/html-render",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/iec-80000-13", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer-ring", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/formatter",
            branch: "main",
            traits: ["Number", "Time", "Conversions"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
    ],
    targets: [

        // MARK: - Core

        .target(
            name: "Tests Core",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Test", package: "test"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Dependency", package: "dependency"),
                .product(name: "Loader", package: "loader"),
                .product(name: "Issue Reporting", package: "issue-reporting"),
                .product(name: "Witnesses", package: "witnesses"),
                .product(name: "Set", package: "set"),
                .product(name: "Set Ordered", package: "set-ordered"),
                .product(name: "Tree Keyed", package: "tree-keyed"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),

        // MARK: - Snapshot

        .target(
            name: "Tests Snapshot",
            dependencies: [
                .target(name: "Tests Core"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "Dependency", package: "dependency"),
                .product(name: "Kernel", package: "kernel"),
                .product(
                    name: "Byte",
                    package: "byte"
                ),
            ]
        ),

        // MARK: - Inline Snapshot

        .target(
            name: "Tests Inline Snapshot",
            dependencies: [
                .target(name: "Tests Snapshot"),
                .target(name: "Tests Apple Testing Bridge"),
                .product(name: "HTML Rendering Core Test Support", package: "html-render"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
            ]
        ),

        // MARK: - Performance

        .target(
            name: "Tests Performance",
            dependencies: [
                .target(name: "Tests Core"),
                .target(name: "Tests Snapshot"),
                .product(name: "Sample", package: "sample"),
                .product(name: "Time", package: "time"),
                .product(name: "Console", package: "console"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Memory Mapping", package: "memory-mapping"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Dependency", package: "dependency"),
                .product(name: "Kernel Clock", package: "kernel"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Thread Pool", package: "threads"),
                .product(name: "JSON", package: "json"),
                .product(name: "Environment", package: "environment"),
                .product(name: "IO Kernel", package: "io-kernel"),
                .product(name: "IEC 80000-13 Formatting", package: "iec-80000-13"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Formatter", package: "formatter"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
            ]
        ),

        // MARK: - Reporter

        .target(
            name: "Tests Reporter",
            dependencies: [
                .target(name: "Tests Core"),
                .product(name: "Path", package: "path"),
                .product(name: "Console", package: "console"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "JSON", package: "json"),
                .product(name: "Time", package: "time"),
                .product(name: "Formatter", package: "formatter"),
            ]
        ),

        // MARK: - Umbrella

        .target(
            name: "Tests",
            dependencies: [
                .target(name: "Tests Core"),
                .target(name: "Tests Reporter"),
                .target(name: "Tests Snapshot"),
                .target(name: "Tests Performance"),
            ]
        ),

        // MARK: - Apple Testing Bridge

        .target(
            name: "Tests Apple Testing Bridge",
            dependencies: [
                .target(name: "Tests Snapshot"),
                .product(name: "Issue Reporting Apple Testing", package: "issue-reporting"),
                .product(name: "Dependency", package: "dependency"),
            ]
        ),

        // MARK: - Test Support

        .target(
            name: "Tests Test Support",
            dependencies: [
                .target(name: "Tests"),
                .product(
                    name: "Test",
                    package: "test"
                ),
                .product(
                    name: "Kernel Test Support",
                    package: "kernel"
                ),
                .product(
                    name: "File System Test Support",
                    package: "file-system"
                ),
            ],
            path: "Tests/Support"
        ),

        // MARK: - Tests

        .testTarget(
            name: "Tests Tests",
            dependencies: [
                .target(name: "Tests"),
                .target(name: "Tests Inline Snapshot"),
                .target(name: "Tests Test Support"),
                .product(name: "HTML Rendering Core", package: "html-render"),
            ],
            // Explicit path: the nested test manifest at Tests/Package.swift makes
            // SwiftPM skip automatic target discovery under Tests/.
            path: "Tests/Tests Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("LifetimeDependence"),
        .enableExperimentalFeature("Lifetimes"),
        .enableExperimentalFeature("SuppressedAssociatedTypes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .enableUpcomingFeature("LifetimeDependence"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
