import Buffer
import Buffer_Linear
import Buffer_Sharing
import Hash_Table
import Hash_Table_Indexed
import Memory
import Set
import Set_Ordered
import Storage
public import Test

extension Test.Exclusion {
    public actor Controller {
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

        private var waiters: [Swift.String: [CheckedContinuation<Void, Never>]] = [:]

        private init() {}
    }
}

extension Test.Exclusion.Controller {
    public static let shared = Test.Exclusion.Controller()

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
