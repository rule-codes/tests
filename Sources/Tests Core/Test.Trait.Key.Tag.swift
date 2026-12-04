public import Buffer
public import Buffer_Linear
public import Buffer_Shared
public import Hash_Indexed_Primitive
public import Hash_Table_Primitive
public import Memory
public import Memory_Allocator
import Set
public import Set_Ordered
public import Storage

extension Test.Trait {
    /// Witness key for tag collection.
    public struct Tag: Sendable {}
}

extension Test.Trait.Tag: Witness.Key {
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
