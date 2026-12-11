extension Test.Environment {
    @frozen public struct Features: Sendable, Codable, Hashable {
        public var nonisolatedNonsendingByDefault: Bool

        public var strictMemorySafety: Bool

        public init(
            nonisolatedNonsendingByDefault: Bool,
            strictMemorySafety: Bool
        ) {
            self.nonisolatedNonsendingByDefault = nonisolatedNonsendingByDefault
            self.strictMemorySafety = strictMemorySafety
        }
    }
}

extension Test.Environment.Features {
    public static var current: Self {
        Self(
            nonisolatedNonsendingByDefault: {
                #if hasFeature(NonisolatedNonsendingByDefault)
                    return true
                #else
                    return false
                #endif
            }(),
            strictMemorySafety: {
                #if hasFeature(StrictMemorySafety)
                    return true
                #else
                    return false
                #endif
            }()
        )
    }
}
