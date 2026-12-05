import Synchronization
public import Test

extension Test {
    /// Global teardown actions executed after all tests complete.
    ///
    /// Static fixtures that hold resources (thread pools, channels, file handles)
    /// register cleanup closures here. The test runner drains these in
    /// `postRunActions` after all tests finish but before the process exits.
    ///
    /// ## Usage
    ///
    /// ```swift
    /// static let shared: MyFixture = {
    ///     let fixture = MyFixture()
    ///     Test.Teardown.register { await fixture.shutdown() }
    ///     return fixture
    /// }()
    /// ```
    ///
    /// ## Thread Safety
    ///
    /// The actions are guarded by a `Mutex`. `drain()` takes them out under
    /// the lock and runs them after it, so an action may register another.
    public enum Teardown {
    }
}

extension Test.Teardown {
    static let actions = Mutex<[@Sendable () async -> Void]>([])

    /// Registers an action to run after all tests complete.
    public static func register(_ action: @Sendable @escaping () async -> Void) {
        actions.withLock { $0.append(action) }
    }

    /// Executes and removes all registered teardown actions.
    public static func drain() async {
        let pending = actions.withLock { actions in
            defer { actions.removeAll() }
            return actions
        }
        for action in pending { await action() }
    }
}
