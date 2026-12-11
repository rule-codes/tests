import Buffer
import Buffer_Linear
import Buffer_Ring
import Buffer_Sharing
import Hash_Table_Indexed
import Memory
import Set
public import Set_Ordered
import Storage
import Store
public import Test
public import Tree_Keyed

extension Test {
    @frozen public struct Plan: Sendable {
        public let tree: __Tree<__TreeColumn.Keyed<Node?, String>>

        internal init(tree: __Tree<__TreeColumn.Keyed<Node?, String>>) {
            self.tree = tree
        }

        internal init(entries: [Entry]) {
            var tree = __Tree<__TreeColumn.Keyed<Node?, String>>()
            for entry in entries {
                tree[Self.components(for: entry.id)] = Node(
                    id: entry.id,
                    modifiers: entry.modifiers,
                    body: entry.body,
                    traits: Test.Trait.Collection(modifiers: entry.modifiers)
                )
            }
            self.tree = tree
        }
    }
}

extension Test.Plan {
    public var entries: [Entry] {
        guard let root = tree.root else { return [] }
        var result: [Entry] = []
        var stack: [__Tree<__TreeColumn.Keyed<Node?, String>>.Position] = [root]
        while let pos = stack.popLast() {
            if let nodeOpt: Node? = tree.peek(at: pos),
                let node = nodeOpt,
                let body = node.body
            {
                result.append(Entry(id: node.id, modifiers: node.modifiers, body: body))
            }
            if let children = tree.children(of: pos) {
                for (_, childPos) in children.reversed() {
                    stack.append(childPos)
                }
            }
        }
        return result
    }

    public var isEmpty: Bool {
        tree.root == nil
    }

    public var count: Int {
        entries.count
    }
}

extension Test.Plan {
    public static func components(for id: Test.ID) -> [String] {
        var path = [id.module]
        if let suite = id.suite {
            path.append(contentsOf: suite.split(separator: ".").map(String.init))
        }
        if !id.name.isEmpty {
            path.append(id.name)
        }
        return path
    }
}

extension Test.Plan {
    public func filter(_ isIncluded: (Entry) -> Bool) -> Self {
        Self(entries: entries.filter(isIncluded))
    }

    public func filter(tags: Test.Trait.Tag.Value) -> Self {
        filter { entry in
            let collection = Test.Trait.Collection(modifiers: entry.modifiers)
            let entryTags = collection[Test.Trait.Tag.self]
            var matches = false
            func match(_ tag: borrowing Swift.String) {
                if entryTags.contains(tag) { matches = true }
            }
            tags.forEach(match)
            return matches
        }
    }

    public func filter(module: Swift.String) -> Self {
        filter { $0.id.module == module }
    }
}

extension Test.Plan {
    public func sorted() -> Self {
        Self(entries: entries.sorted { $0.id < $1.id })
    }
}
