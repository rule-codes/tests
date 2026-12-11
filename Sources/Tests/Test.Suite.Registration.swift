public import Test

extension Test.Suite {
    @frozen public struct Registration: Sendable {
        public let id: Test.ID

        public let modifiers: [Test.Trait.Collection.Modifier]

        public init(
            id: Test.ID,
            modifiers: [Test.Trait.Collection.Modifier] = []
        ) {
            self.id = id
            self.modifiers = modifiers
        }
    }
}
