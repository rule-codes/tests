public import Test

extension Test.Plan {
    @frozen public struct Node: Sendable {
        public let id: Test.ID

        public let modifiers: [Test.Trait.Collection.Modifier]

        public let body: Test.Body?

        public var traits: Test.Trait.Collection

        public init(
            id: Test.ID,
            modifiers: [Test.Trait.Collection.Modifier] = [],
            body: Test.Body? = nil,
            traits: Test.Trait.Collection = Test.Trait.Collection()
        ) {
            self.id = id
            self.modifiers = modifiers
            self.body = body
            self.traits = traits
        }
    }
}

extension Test.Plan.Node {
    public var isSuite: Bool { body == nil }

    public var isTest: Bool { body != nil }
}
