public import Test

extension Test {
    @frozen public struct Reporter: Sendable {
        private let _makeSink: @Sendable () -> Sink

        public init(_ makeSink: @escaping @Sendable () -> Sink) {
            self._makeSink = makeSink
        }
    }
}

extension Test.Reporter {
    public func sink() -> Sink {
        _makeSink()
    }
}

extension Test.Reporter {
    public static func tee(_ first: Test.Reporter, _ second: Test.Reporter) -> Test.Reporter {
        Test.Reporter { .tee(first.sink(), second.sink()) }
    }
}
