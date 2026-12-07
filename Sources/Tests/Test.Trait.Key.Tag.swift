public import Dependency
public import Buffer
public import Buffer_Linear
public import Buffer_Sharing
public import Hash_Table
public import Hash_Table_Indexed
public import Memory
import Set
public import Set_Ordered
public import Storage

extension Test.Trait {
    /// Dependency key for tag collection.
    public struct Tag: Sendable {}
}

extension Test.Trait.Tag: Dependency.Key {
    public typealias Value = __SetOrdered<
        Buffer<
            Hash.Indexed<
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Swift.String>>.Linear
            >
        >.Shared
    >

    @inlinable
    public static var liveValue: Value { .init() }
}
