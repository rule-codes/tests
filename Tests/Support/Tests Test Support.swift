public import Source
import Synchronization
public import Test
public import Tests

extension Test::Test.Benchmark.Measurement {
    public static func with(_ milliseconds: [Int]) -> Self {
        Self(durations: milliseconds.map { .milliseconds($0) })
    }
}

extension Test::Test.Plan.Entry {
    public static func stub(
        _ name: Swift.String,
        module: Swift.String = "TestModule",
        modifiers: [Test::Test.Trait.Collection.Modifier] = [],
        body: Test::Test.Body = .sync {}
    ) -> Self {
        .init(
            id: .stub(name, module: module),
            modifiers: modifiers,
            body: body
        )
    }
}

extension Test::Test.Reporter {
    public final class Spy: Test::Test.Reporter.Sink.Implementation, @unchecked Sendable {
        private let _events = Mutex<[Test::Test.Event]>([])

        public init() {}
    }
}

extension Test::Test.Reporter.Spy {
    public var events: [Test::Test.Event] {
        _events.withLock { $0 }
    }

    public func send(_ event: Test::Test.Event) async {
        _events.withLock { $0.append(event) }
    }

    public func finish() async {}

    public static func make() -> (Test::Test.Reporter, Test::Test.Reporter.Spy) {
        let spy = Test::Test.Reporter.Spy()
        let reporter = Test::Test.Reporter {
            Test::Test.Reporter.Sink(spy)
        }
        return (reporter, spy)
    }
}

extension Test::Test.ID {
    public static func stub(
        _ name: Swift.String,
        module: Swift.String = "TestModule",
        suite: Swift.String? = nil
    ) -> Self {
        .init(
            module: module,
            suite: suite,
            name: name,
            sourceLocation: Source.Location(fileID: "\(module)/Stub.swift", line: 1, column: 1)
        )
    }
}

extension Source.Location {
    public static func stub(line: Text.Line.Number = 1, column: Text.Line.Column = 1) -> Self {
        .init(fileID: "TestModule/Stub.swift", line: line, column: column)
    }
}
