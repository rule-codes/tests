public import Dependency
extension Test.Trait {
    @frozen public struct Enabled: Sendable {
        public let isEnabled: Bool

        public let comment: Test.Text?

        public init(isEnabled: Bool, comment: Test.Text? = nil) {
            self.isEnabled = isEnabled
            self.comment = comment
        }
    }
}

extension Test.Trait.Enabled: Dependency.Key {
    public typealias Value = Test.Trait.Enabled?

    @inlinable
    public static var liveValue: Test.Trait.Enabled? { nil }
}
