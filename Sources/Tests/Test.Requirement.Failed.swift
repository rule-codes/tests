public import Test

extension Test.Requirement {
    @frozen public struct Failed: Swift.Error, Sendable {
        public let message: Test.Text

        public let sourceLocation: Source.Location

        public init(message: Test.Text, sourceLocation: Source.Location) {
            self.message = message
            self.sourceLocation = sourceLocation
        }
    }
}

extension Test.Requirement.Failed: CustomStringConvertible {
    public var description: Swift.String {
        "\(message.plain) at \(sourceLocation)"
    }
}
