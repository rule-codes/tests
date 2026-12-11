#if SwiftSyntax
    import Synchronization
    public import Test

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #elseif canImport(ucrt)
        import ucrt
    #endif

    extension Test::Test.Snapshot.Inline {
        public final class State: Sendable {
            private let mutex = Mutex<[Swift.String: [Entry]]>([:])

            public init() {}
        }
    }

    extension Test::Test.Snapshot.Inline.State {
        private static let _installExitHandler: Void = {
            atexit {
                let state = Test::Test.Snapshot.Inline.state
                guard !state.isEmpty else { return }
                do throws(Test::Test.Snapshot.Inline.Rewriter.Error) {
                    try Test::Test.Snapshot.Inline.Rewriter.write(from: state.drain())
                } catch {
                    print(
                        "Warning: Failed to write inline snapshots from atexit: \(error)"
                    )
                }
            }
        }()

        public func register(_ entry: Entry) {
            _ = Self._installExitHandler
            mutex.withLock { entries in
                entries[entry.filePath, default: []].append(entry)
            }
        }

        public func drain() -> [Swift.String: [Entry]] {
            mutex.withLock { entries in
                let result = entries
                entries.removeAll()
                return result
            }
        }

        public var isEmpty: Bool {
            mutex.withLock { $0.isEmpty }
        }
    }
#endif
