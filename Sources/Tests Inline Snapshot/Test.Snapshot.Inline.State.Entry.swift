#if SwiftSyntax
    public import Test

    extension Test::Test.Snapshot.Inline.State {
        /// A pending inline snapshot entry awaiting source file write-back.
        ///
        /// Captures all information needed to locate the call site in source
        /// and insert or update the trailing closure with the snapshot value.
        public struct Entry: Sendable {
            /// The expected value from the trailing closure, or `nil` on first run.
            public let expected: Swift.String?

            /// The captured snapshot value.
            public let actual: Swift.String

            /// Whether this entry was produced in recording mode.
            public let wasRecording: Bool

            // swift-linter:disable:next raw concept
            // REASON: the #filePath text of the snapshot's call site, kept for the source rewriter; a leaf as Source.Location.filePath is, and File.Path refuses what a #filePath remapping or an empty location may hold.
            /// Path to the source file containing the call site.
            public let filePath: Swift.String

            /// The enclosing function name.
            public let function: Swift.String

            /// Line number of the call site (1-based).
            public let line: Text.Line.Number

            /// Column number of the call site (1-based).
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
