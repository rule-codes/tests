extension Test.Environment {
    @frozen public struct Optimization: Sendable, Codable, Hashable, CustomStringConvertible {
        public let rawValue: Swift.String

        public init(rawValue: Swift.String) {
            self.rawValue = rawValue
        }
    }
}

extension Test.Environment.Optimization {
    public static let debug = Self(rawValue: "debug")

    public static let release = Self(rawValue: "release")

    public static var current: Self {
        var isDebug = false
        assert(
            {
                isDebug = true
                return true
            }()
        )
        return isDebug ? .debug : .release
    }

    public var description: Swift.String { rawValue }
}
