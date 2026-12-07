public import Dependency
extension Test.Trait {
    /// Dependency key for time limit configuration.
    public struct Timeout: Sendable {}
}

extension Test.Trait.Timeout: Dependency.Key {
    public typealias Value = Swift.Duration?

    @inlinable
    public static var liveValue: Swift.Duration? { nil }
}
