public import Dependency
extension Test.Trait {
    @frozen public struct Bug: Sendable {
        public let id: Swift.String

        public let comment: Test.Text?

        public init(id: Swift.String, comment: Test.Text? = nil) {
            self.id = id
            self.comment = comment
        }
    }
}

extension Test.Trait.Bug: Dependency.Key {
    public typealias Value = Test.Trait.Bug?

    @inlinable
    public static var liveValue: Test.Trait.Bug? { nil }
}
