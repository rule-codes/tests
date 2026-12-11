public import Dependency
extension Test.Trait {
    @frozen public struct Exclusive: Sendable {
        public let group: Swift.String

        public init(group: Swift.String) {
            self.group = group
        }
    }
}

extension Test.Trait.Exclusive {
    public static let globalGroup = "__global__"
}

extension Test.Trait.Exclusive: Dependency.Key {
    public typealias Value = Test.Trait.Exclusive?

    @inlinable
    public static var liveValue: Test.Trait.Exclusive? { nil }
}
