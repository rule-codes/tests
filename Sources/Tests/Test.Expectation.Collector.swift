public import Dependency
import Synchronization
public import Test

extension Test.Expectation {
    public final class Collector: Sendable {
        private let _storage = Mutex<[Test.Expectation]>([])

        public init() {}
    }
}

extension Test.Expectation.Collector {
    @frozen public enum Key: Dependency.Key {
    }

    public static var current: Test.Expectation.Collector? {
        Dependency.Scope.current[Key.self]
    }

    public func record(_ expectation: Test.Expectation) {
        _storage.withLock { $0.append(expectation) }
    }

    public func drain() -> [Test.Expectation] {
        _storage.withLock {
            let result = $0
            $0 = []
            return result
        }
    }

    public var hasFailures: Bool {
        _storage.withLock { $0.contains { $0.isFailing } }
    }
}

extension Test.Expectation.Collector.Key {
    public static var liveValue: Test.Expectation.Collector? { nil }
    public static var testValue: Test.Expectation.Collector? { nil }
}

extension Test.Expectation.Collector {
    public static func with<T, E: Swift.Error>(
        _ collector: Test.Expectation.Collector,
        operation: () throws(E) -> T
    ) throws(E) -> T {
        try Dependency.Scope.with({ $0[Key.self] = collector }, operation: operation)
    }

    public static func with<T, E: Swift.Error>(
        _ collector: Test.Expectation.Collector,
        operation: () async throws(E) -> T
    ) async throws(E) -> T {
        try await Dependency.Scope.with({ $0[Key.self] = collector }, operation: operation)
    }
}
