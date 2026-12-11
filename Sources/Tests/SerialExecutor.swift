internal import Executor

@MainActor
public func serialized<E: Swift.Error>(
    @_implicitSelfCapture operation: @isolated(any) () async throws(E) -> Void
) async throws(E) {
    try await Executor.Hook.Slot.global.intercept(with: redirect) { () async throws(E) in
        try await operation()
    }
}

public func serialized<E: Swift.Error>(
    operation: () throws(E) -> Void
) throws(E) {
    try Executor.Hook.Slot.global.intercept(with: redirect, operation)
}

private let redirect = Executor.Hook.Interceptor { job in
    MainActor.shared.enqueue(job)
    return .taken
}
