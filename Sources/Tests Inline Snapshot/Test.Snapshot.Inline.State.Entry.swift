#if SwiftSyntax
    public import Test

    extension Test::Test.Snapshot.Inline.State {
        @frozen public struct Entry: Sendable {
            public let expected: Swift.String?

            public let actual: Swift.String

            public let wasRecording: Bool

            // swift-linter:disable:next raw concept
            // REASON: the #filePath text of the snapshot's call site, kept for the source rewriter; a leaf as Source.Location.filePath is, and File.Path refuses what a #filePath remapping or an empty location may hold.
            public let filePath: Swift.String

            public let function: Swift.String

            public let line: Text.Line.Number

            public let column: Text.Line.Column

            public init(
                expected: Swift.String?,
                actual: Swift.String,
                wasRecording: Bool,
                // swift-linter:disable:next raw concept
                // REASON: the #filePath text of the snapshot's call site, kept for the source rewriter; a leaf as Source.Location.filePath is, and File.Path refuses what a #filePath remapping or an empty location may hold.
                filePath: Swift.String,
                function: Swift.String,
                line: Text.Line.Number,
                column: Text.Line.Column
            ) {
                self.expected = expected
                self.actual = actual
                self.wasRecording = wasRecording
                self.filePath = filePath
                self.function = function
                self.line = line
                self.column = column
            }
        }
    }
#endif
