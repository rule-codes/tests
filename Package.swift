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
        .library(name: "Tests", targets: ["Tests"]),
        .library(name: "Tests Inline Snapshot", targets: ["Tests Inline Snapshot"]),
        .library(name: "Tests Apple Testing Bridge", targets: ["Tests Apple Testing Bridge"]),
        .library(name: "Tests Test Support", targets: ["Tests Test Support"]),
    ],
    traits: [
        .trait(name: "SwiftSyntax", description: "Inline snapshots, which rewrite the test's source with swift-syntax")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso-9899", branch: "main", traits: ["String"]),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/test", branch: "main"),
        .package(url: "https://github.com/rule-codes/source", branch: "main"),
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
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tree",
            branch: "main",
            traits: ["Dictionary"]
        ),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/executor", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/thread", branch: "main"),
        .package(url: "https://github.com/rule-codes/io-kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/sample",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/environment", branch: "main", traits: [.defaults, "Test", "TestApple"]),
        .package(
            url: "https://github.com/rule-codes/html-render",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/iec-80000-13", branch: "main", traits: ["Formatter"]),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Ring", "Sharing"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/formatter",
            branch: "main",
            traits: ["Number", "Time", "Conversions"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9945", branch: "main"),
        .package(url: "https://github.com/rule-codes/microsoft-windows-32", branch: "main", traits: ["Clock"]),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
    ],
    targets: [
        .target(
            name: "Tests",
            dependencies: [
                .product(name: "Source", package: "source"),
                .product(name: "Test", package: "test"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Dependency", package: "dependency"),
                .product(name: "Executor", package: "executor"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Environment", package: "environment"),
                .product(name: "Environment Test", package: "environment"),
                .product(name: "Set", package: "set"),
                .product(name: "Set Ordered", package: "set"),
                .product(name: "Tree Keyed", package: "tree"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "File System", package: "file-system"),
                .product(name: "JSON", package: "json"),
                .product(name: "ISO 9899 String", package: "iso-9899"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Sample", package: "sample"),
                .product(name: "Time", package: "time"),
                .product(
                    name: "ISO 9945 Kernel Time",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(
                    name: "Microsoft Windows 32 Kernel Time",
                    package: "microsoft-windows-32",
                    condition: .when(platforms: [.windows])
                ),
                .product(name: "Console", package: "console"),
                .product(name: "Memory Mapping", package: "memory-mapping"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Thread", package: "thread"),
                .product(name: "IO Kernel", package: "io-kernel"),
                .product(name: "IEC 80000-13 Formatting", package: "iec-80000-13"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Formatter", package: "formatter"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .target(
            name: "Tests Inline Snapshot",
            dependencies: [
                .target(name: "Tests"),
                .target(name: "Tests Apple Testing Bridge"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Tests Apple Testing Bridge",
            dependencies: [
                .target(name: "Tests"),
                .product(name: "Environment Test Apple", package: "environment"),
                .product(name: "Dependency", package: "dependency"),
            ]
        ),
        .target(
            name: "Tests Test Support",
            dependencies: [
                .target(name: "Tests"),
                .product(name: "Kernel Test Support", package: "kernel"),
                .product(name: "File System Test Support", package: "file-system"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Tests Tests",
            dependencies: [
                .target(name: "Tests"),
                .target(name: "Tests Inline Snapshot"),
                .target(name: "Tests Test Support"),
                .product(name: "HTML Render", package: "html-render"),
            ],
            path: "Tests/Tests Tests"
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
