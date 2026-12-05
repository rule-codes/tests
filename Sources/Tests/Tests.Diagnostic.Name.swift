extension Tests.Diagnostic {
    /// The names of the test a diagnostic is for.
    public struct Name: Sendable, Hashable {
        /// Test function name.
        public let test: Swift.String

        /// Suite name, if any (dot-separated for nested suites).
        public let suite: Swift.String?

        /// Fully qualified name: `Module.Suite.name` or `Module.name`.
        public let qualified: Swift.String

        public init(test: Swift.String, suite: Swift.String? = nil, qualified: Swift.String) {
            self.test = test
            self.suite = suite
            self.qualified = qualified
        }
    }
}
