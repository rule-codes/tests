public import Cardinal
import Kernel
import Tagged
import Time

extension Test {
    @frozen public struct Environment: Sendable, Hashable {
        public var architecture: Swift.String

        public var processors: Processors

        public var memoryBytes: Cardinal

        public var version: Version

        public var optimization: Optimization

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
}
