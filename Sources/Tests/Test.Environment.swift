public import Cardinal
import Kernel
import Tagged
import Time

extension Test {
    /// Runtime and compile-time environment fingerprint for performance diagnostics.
    ///
    /// Captures hardware characteristics, compiler settings, and feature flags
    /// that affect performance measurement. Used to explain regressions caused
    /// by environment differences (e.g., debug vs release, feature flags enabled).
    public struct Environment: Sendable, Hashable {
        /// CPU architecture (e.g., "arm64", "x86_64").
        public var architecture: Swift.String

        /// The number of physical and logical processors.
        public var processors: Processors

        /// Total physical memory in bytes.
        public var memoryBytes: Cardinal

        /// The versions of the operating system and of the Swift compiler.
        public var version: Version

        /// Build optimization level.
        public var optimization: Optimization

        /// Enabled Swift feature flags.
        ///
        /// Note: detects flags for the *swift-tests* compilation unit, not necessarily
        /// the test target's compilation unit. Still valuable for diagnosing whether
        /// the test framework itself was compiled with those flags.
        public var features: Features

        public init(
            architecture: Swift.String,
            processors: Processors,
            memoryBytes: Cardinal,
            version: Version,
            optimization: Optimization,
            features: Features
        ) {
            self.architecture = architecture
            self.processors = processors
            self.memoryBytes = memoryBytes
            self.version = version
            self.optimization = optimization
            self.features = features
        }
    }
}

extension Test.Environment {
    /// Captures the current runtime and compile-time environment.
    public static func capture() -> Self {
        let system = Kernel.Name.current.map { "\($0.system) \($0.release)" } ?? "unknown"
        let memory = Memory.Physical.capacity.underlying
        return Self(
            architecture: _architecture,
            processors: .init(
                physical: Cardinal(UInt(clamping: Int(CPU.Core.count))),
                logical: Cardinal(UInt(clamping: Int(CPU.Logical.count)))
            ),
            memoryBytes: memory,
            version: .init(system: system, swift: _swiftVersion),
            optimization: .current,
            features: .current
        )
    }

    /// Human-readable fingerprint for file keying and display.
    ///
    /// Example: `"arm64-10c-debug-nnbd-sms"` or `"x86_64-8c-release"`
    public var fingerprint: Swift.String {
        var parts = [architecture, "\(processors.physical)c"]
        parts.append(optimization.rawValue)
        if features.nonisolatedNonsendingByDefault { parts.append("nnbd") }
        if features.strictMemorySafety { parts.append("sms") }
        return parts.joined(separator: "-")
    }
}

extension Test.Environment {
    private static var _architecture: Swift.String {
        #if arch(arm64)
            "arm64"
        #elseif arch(x86_64)
            "x86_64"
        #elseif arch(i386)
            "i386"
        #else
            "unknown"
        #endif
    }

    private static var _swiftVersion: Swift.String {
        #if swift(>=6.2)
            "6.2"
        #elseif swift(>=6.1)
            "6.1"
        #elseif swift(>=6.0)
            "6.0"
        #else
            "< 6.0"
        #endif
    }
}

extension Test.Environment {
    // swift-format-ignore
    @available(*, deprecated, message: "rewrite: init(architecture: $0, processors: .init(physical: Cardinal(UInt(clamping: $1)), logical: Cardinal(UInt(clamping: $2))), memoryBytes: $3, version: .init(system: $4, swift: $5), optimization: $6, features: $7)")
    public init(
        architecture: Swift.String,
        physicalCPUCount: Int,
        logicalCPUCount: Int,
        memoryBytes: Cardinal,
        osVersion: Swift.String,
        swiftVersion: Swift.String,
        optimization: Optimization,
        features: Features
    ) {
        self.init(
            architecture: architecture,
            processors: .init(
                physical: Cardinal(UInt(clamping: physicalCPUCount)),
                logical: Cardinal(UInt(clamping: logicalCPUCount))
            ),
            memoryBytes: memoryBytes,
            version: .init(system: osVersion, swift: swiftVersion),
            optimization: optimization,
            features: features
        )
    }

    @available(*, deprecated, message: "processors.physical is a Cardinal")
    public var physicalCPUCount: Int {
        get { Int(clamping: processors.physical) }
        set { processors.physical = Cardinal(UInt(clamping: newValue)) }
    }

    @available(*, deprecated, message: "processors.logical is a Cardinal")
    public var logicalCPUCount: Int {
        get { Int(clamping: processors.logical) }
        set { processors.logical = Cardinal(UInt(clamping: newValue)) }
    }

    @available(*, deprecated, renamed: "version.system")
    public var osVersion: Swift.String {
        get { version.system }
        set { version.system = newValue }
    }

    @available(*, deprecated, renamed: "version.swift")
    public var swiftVersion: Swift.String {
        get { version.swift }
        set { version.swift = newValue }
    }
}
