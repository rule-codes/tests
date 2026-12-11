public import Cardinal
public import Dependency
import Synchronization
public import Test

extension Test.Snapshot {
    public final class Counter: Sendable {
        private let counts = Mutex<[Swift.String: Int]>([:])

        public init() {}
    }

    public static var counter: Counter {
        Dependency.Scope.current[Counter.Key.self]
    }
}

extension Test.Snapshot.Counter {
    public func next(for key: Swift.String) -> Cardinal {
        counts.withLock { counts in
            let next = (counts[key] ?? 0) + 1
            counts[key] = next
            return Cardinal(UInt(clamping: next))
        }
    }

    public func reset() {
        counts.withLock { $0.removeAll() }
    }

    public func reset(for key: Swift.String) {
        _ = counts.withLock { $0.removeValue(forKey: key) }
    }
}

extension Test.Snapshot.Counter {
    @frozen public enum Key: Dependency.Key {
    }
}

extension Test.Snapshot.Counter.Key {
    public typealias Value = Test.Snapshot.Counter
    public static var liveValue: Value { Value() }
    public static var testValue: Value { Value() }
}

extension Test.Snapshot.Counter {
    // swift-linter:disable:next raw concept
    // REASON: the #filePath text of the test's call site, only ever part of a counter key; a leaf as Source.Location.filePath is, and File.Path refuses what a #filePath remapping or an empty location may hold.
    public static func key(filePath: Swift.String, function: Swift.String) -> Swift.String {
        "\(filePath)/\(function)"
    }
}

extension Test.Snapshot {
    public static func with<T, E: Swift.Error>(
        _ counter: Counter = Counter(),
        operation: () throws(E) -> T
    ) throws(E) -> T {
        try Dependency.Scope.with({ $0[Counter.Key.self] = counter }, operation: operation)
    }

    public static func with<T, E: Swift.Error>(
        _ counter: Counter = Counter(),
        operation: () async throws(E) -> T
    ) async throws(E) -> T {
        try await Dependency.Scope.with({ $0[Counter.Key.self] = counter }, operation: operation)
    }
}

extension Test.Snapshot.Counter {
    @available(*, deprecated, message: "next(for:) gives a Cardinal")
    @_disfavoredOverload
    public func next(for key: Swift.String) -> Int {
        Int(clamping: next(for: key) as Cardinal)
    }
}
