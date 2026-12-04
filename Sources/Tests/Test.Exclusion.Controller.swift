import Buffer
import Buffer_Linear
import Buffer_Shared
import Hash_Indexed_Primitive
import Hash_Table_Primitive
import Memory
import Memory_Allocator
import Set
import Set_Ordered
import Storage
public import Test

extension Test.Exclusion {
    /// Actor that provides mutual exclusion for test execution.
    ///
    /// Uses a keyed semaphore pattern: tests with the same group key
    /// are mutually exclusive.
    public actor Controller {
        /// Tracks which groups are currently running.
        private var runningGroups:
            __SetOrdered<
                Buffer<
                    Hash.Indexed<
                        Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Swift.String>>
                            .Linear
                    >
                >.Shared
            > =
                .init()

        /// Continuations waiting for access, keyed by group.
        private var waiters: [Swift.String: [CheckedContinuation<Void, Never>]] = [:]

        /// Private init for singleton.
        private init() {}
    }
}

extension Test.Exclusion.Controller {
    /// Shared singleton instance.
    public static let shared = Test.Exclusion.Controller()

    /// Executes an operation with exclusive access to the specified group.
    ///
    /// If another operation is currently running with the same group,
    /// this will suspend until that operation completes.
    ///
    /// - Parameters:
    ///   - group: The exclusion group.
    ///   - operation: The operation to execute.
    /// - Returns: The result of the operation.
    /// - Throws: Rethrows any error from the operation.
    public func exclusive<T: Sendable, E: Swift.Error>(
        group: Swift.String,
        _ operation: @Sendable () async throws(E) -> T
    ) async throws(E) -> T {
        while runningGroups.contains(group) {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                waiters[group, default: []].append(continuation)
            }
        }

        runningGroups.insert(group)

        do throws(E) {
            let result = try await operation()
            release(group: group)
            return result
        } catch {
            release(group: group)
            throw error
        }
    }

    /// Releases the lock for a group and resumes one waiter.
    private func release(group: Swift.String) {
        _ = runningGroups.remove(group)

        if var groupWaiters = waiters[group], !groupWaiters.isEmpty {
            let next = groupWaiters.removeFirst()
            if groupWaiters.isEmpty {
                waiters.removeValue(forKey: group)
            } else {
                waiters[group] = groupWaiters
            }
            next.resume()
        }
    }
}

extension Test.Exclusion.Controller {
    @available(*, deprecated, renamed: "exclusive(group:_:)")
    public func withExclusiveAccess<T: Sendable, E: Swift.Error>(
        group: Swift.String,
        _ operation: @Sendable () async throws(E) -> T
    ) async throws(E) -> T {
        try await exclusive(group: group, operation)
    }
}
