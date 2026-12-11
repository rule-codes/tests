public import Test

extension Test.Reporter {
    public static var null: Test.Reporter {
        Test.Reporter {
            Sink(NullSink())
        }
    }
}

extension Test.Reporter {
    private final class NullSink: Sink.Implementation, Sendable {
        func send(_ event: Test.Event) async {}
        func finish() async {}
    }
}
