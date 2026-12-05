public import Test

extension Test.Reporter {
    /// A reporter that discards all events.
    ///
    /// Useful for benchmarking or when output is not needed.
    /// For human-readable output, use `.console` from the
    /// Test Reporters package.
    public static var null: Test.Reporter {
        Test.Reporter {
            Sink(NullSink())
        }
    }
}

extension Test.Reporter {
    // WHY: Category D — structural Sendable workaround.
    /// Null sink that discards all events.
    private final class NullSink: Sink.Implementation, Sendable {
        func send(_ event: Test.Event) async {}
        func finish() async {}
    }
}
