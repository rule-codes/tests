public import Dependency
extension Test.Trait {
    @frozen public struct Timed: Sendable {}
}

extension Test.Trait.Timed: Dependency.Key {
    public typealias Value = Test.Benchmark.Configuration?

    @inlinable
    public static var liveValue: Test.Benchmark.Configuration? { nil }
}
