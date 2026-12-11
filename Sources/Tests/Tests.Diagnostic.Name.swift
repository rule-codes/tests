extension Tests.Diagnostic {
    @frozen public struct Name: Sendable, Hashable {
        public let test: Swift.String

        public let suite: Swift.String?

        public let qualified: Swift.String

        public init(test: Swift.String, suite: Swift.String? = nil, qualified: Swift.String) {
            self.test = test
            self.suite = suite
            self.qualified = qualified
        }
    }
}
