public import Dependency
extension Test.Trait {
    /// Dependency key for serial execution.
    public struct Serialized: Sendable {}
}

extension Test.Trait.Serialized: Dependency.Key {
    public typealias Value = Bool

    @inlinable
    public static var liveValue: Bool { false }
}
