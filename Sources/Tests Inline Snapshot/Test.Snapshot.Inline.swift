#if SwiftSyntax
    public import Test

    extension Test::Test.Snapshot.Inline {
        /// Global state accumulator for the current test run.
        ///
        /// Entries are registered during test execution via ``assertInlineSnapshot``
        /// and drained by the runner's post-run write-back hook. The ``State``
        /// class uses a `Mutex` internally for concurrent safety.
        ///
        /// Process-global singleton is appropriate here — inline snapshot collection
        /// spans the entire test run and must survive across individual test scopes.
        public static let state = State()
    }

    extension Test::Test.Snapshot.Inline {
        // swiftlint:disable function_parameter_count
        /// Resolves an inline snapshot against the closure-provided expected value.
        ///
        /// Each recording mode behaves as it does for a file-backed snapshot: recording a
        /// value (`.all`, or a missing one under `.missing` and `.failed`) passes, and only a
        /// mismatch, or a missing value under `.never`, fails.
        ///
        /// Returns a failure message, or `nil` when the snapshot matches or was recorded.
        static func resolve<Value>(
            actual: Swift.String,
            strategy: Test::Test.Snapshot.Strategy<Value, Swift.String>,
            expected: (() -> Swift.String)?,
            mode: Test::Test.Snapshot.Recording,
            filePath: Swift.String,
            line: Int,
            column: Int,
            function: Swift.String
        ) -> Swift.String? {
            let expectedValue = expected?()

            func register() {
                state.register(
                    .init(
                        expected: expectedValue,
                        actual: actual,
                        wasRecording: true,
                        filePath: filePath,
                        function: function,
                        line: Text.Line.Number(UInt(line)),
                        column: Text.Line.Column(_unchecked: Cardinal(UInt(column)))
                    )
                )
            }

            switch mode {
            case .all:
                register()
                return nil

            case .missing where expectedValue == nil:
                register()
                return nil

            case .missing, .never:
                guard let expectedValue else {
                    return mode == .never
                        ? "No inline snapshot found. Run with record mode '.missing' or '.all'."
                        : nil
                }
                if let diff = strategy.diffing.diff(expectedValue, actual) {
                    return diff.message(prefix: "Inline snapshot does not match.")
                }
                return nil

            case .failed:
                guard let expectedValue else {
                    register()
                    return nil
                }
                if let diff = strategy.diffing.diff(expectedValue, actual) {
                    register()
                    return diff.message(
                        prefix: "Inline snapshot mismatch. Updated recorded. Re-run to assert."
                    )
                }
                return nil
            }
        }
        // swiftlint:enable function_parameter_count
    }
#endif
