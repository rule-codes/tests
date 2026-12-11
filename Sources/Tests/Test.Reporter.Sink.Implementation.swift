extension Test.Reporter.Sink {
    public protocol Implementation: Sendable {
        func send(_ event: Test.Event) async

        func finish() async
    }
}
