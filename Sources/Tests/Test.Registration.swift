public import Test

extension Test {
    @frozen public struct Registration: Sendable {
        public let id: Test.ID

        public let modifiers: [Test.Trait.Collection.Modifier]

        public let body: Test.Body

        public let suiteID: Swift.String?

        public init(
            id: Test.ID,
            modifiers: [Test.Trait.Collection.Modifier] = [],
            body: Test.Body,
            suiteID: Swift.String? = nil
        ) {
            self.id = id
            self.modifiers = modifiers
            self.body = body
            self.suiteID = suiteID
        }
    }
}
