internal import Executor

/// Performs an operation with every task it enqueues on the global executor running on the main executor instead.
///
/// This makes async tests deterministic: the tasks run one at a time, in the order they were enqueued, rather than
/// as the runtime's scheduling decides. It installs a redirect on the global enqueue hook for the duration of the
/// operation; any task enqueued on the global executor meanwhile, by any code, is redirected. Where the runtime has
/// no such hook, the operation runs normally.
///
/// ```swift
/// await serialized {
///     // All async work here runs serially and deterministically
/// }
/// ```
///
/// - Warning: Only use this in tests. Do not use in production code.
/// - Parameter operation: The async operation to perform serially.
@MainActor
public func serialized<E: Swift.Error>(
    @_implicitSelfCapture operation: @isolated(any) () async throws(E) -> Void
) async throws(E) {
    try await Executor.Hook.Slot.global.intercept(with: redirect) { () async throws(E) in
        try await operation()
    }
}

/// Performs a synchronous operation with every task it enqueues on the global executor running on the main
/// executor instead.
///
/// - Warning: Only use this in tests. Do not use in production code.
/// - Parameter operation: The operation to perform.
public func serialized<E: Swift.Error>(
    operation: () throws(E) -> Void
) throws(E) {
    try Executor.Hook.Slot.global.intercept(with: redirect, operation)
}

private let redirect = Executor.Hook.Interceptor { job in
    MainActor.shared.enqueue(job)
    return .taken
}
