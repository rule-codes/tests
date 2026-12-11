import Synchronization

extension Tests.Diagnostic {
    public final class Collector: Sendable {
        private let _storage = Mutex<[Tests.Diagnostic]>([])

        public init() {}
    }
}

extension Tests.Diagnostic.Collector {
    public static let shared = Tests.Diagnostic.Collector()

    public func append(_ diagnostic: Tests.Diagnostic) {
        _storage.withLock { $0.append(diagnostic) }
    }

    public func drain() -> [Tests.Diagnostic] {
        _storage.withLock { diagnostics in
            let result = diagnostics
            diagnostics.removeAll()
            return result
        }
    }

    public var isEmpty: Bool {
        _storage.withLock { $0.isEmpty }
    }
}
