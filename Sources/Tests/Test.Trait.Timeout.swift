extension Test.Trait {
    /// Witness key for time limit configuration.
    public struct Timeout: Sendable {}
}

extension Test.Trait.Timeout: Witness.Key {
    public typealias Value = Swift.Duration?

    @inlinable
    public static var liveValue: Swift.Duration? { nil }
}

extension Test.Trait {
    @available(*, deprecated, renamed: "Test.Trait.Timeout")
    public typealias TimeLimit = Timeout
}
