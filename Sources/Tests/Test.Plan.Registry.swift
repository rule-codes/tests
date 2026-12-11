public import Test
internal import Tree_Keyed

extension Test.Plan {
    @frozen public struct Registry: ~Copyable, Sendable {
        private var entries: [Entry]

        private var suites: [Test.Suite.Registration]

        public init() {
            self.entries = []
            self.suites = []
        }
    }
}

extension Test.Plan.Registry {
    public mutating func add(suite: Test.Suite.Registration) {
        suites.append(suite)
    }

    public mutating func add(
        id: Test.ID,
        modifiers: [Test.Trait.Collection.Modifier] = [],
        body: Test.Body
    ) {
        entries.append(Test.Plan.Entry(id: id, modifiers: modifiers, body: body))
    }

    public mutating func add<E: Swift.Error>(
        id: Test.ID,
        modifiers: [Test.Trait.Collection.Modifier] = [],
        body: @escaping @Sendable () throws(E) -> Void
    ) {
        add(id: id, modifiers: modifiers, body: .sync(body))
    }

    public mutating func add<E: Swift.Error>(
        id: Test.ID,
        modifiers: [Test.Trait.Collection.Modifier] = [],
        body: @escaping @Sendable () async throws(E) -> Void
    ) {
        add(id: id, modifiers: modifiers, body: .async(body))
    }

    public consuming func finalize() -> Test.Plan {
        var tree = __Tree<__TreeColumn.Keyed<Test.Plan.Node?, String>>()

        for suite in suites {
            tree[Test.Plan.components(for: suite.id)] = Test.Plan.Node(
                id: suite.id,
                modifiers: suite.modifiers,
                body: nil
            )
        }

        for entry in entries {
            tree[Test.Plan.components(for: entry.id)] = Test.Plan.Node(
                id: entry.id,
                modifiers: entry.modifiers,
                body: entry.body,
                traits: Test.Trait.Collection(modifiers: entry.modifiers)
            )
        }

        if let root = tree.root {
            Self.propagate(through: &tree, from: root, inherited: [])
        }

        return Test.Plan(tree: tree)
    }

    public var count: Int {
        entries.count
    }
}

extension Test.Plan.Registry {
    private static func propagate(
        through tree: inout __Tree<__TreeColumn.Keyed<Test.Plan.Node?, String>>,
        from position: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, String>>.Position,
        inherited: [Test.Trait.Collection.Modifier]
    ) {
        let passDown: [Test.Trait.Collection.Modifier]

        switch tree.peek(at: position) as Test.Plan.Node?? {
        case nil:
            return

        case .some(nil):
            passDown = inherited

        case .some(.some(var node)):
            node.traits = Test.Trait.Collection(modifiers: inherited + node.modifiers)
            do throws(__Tree<__TreeColumn.Keyed<Test.Plan.Node?, String>>.Error) {
                try tree.update(at: position, node)
            } catch {
            }
            passDown = inherited + node.modifiers
        }

        guard let children = tree.children(of: position) else { return }
        for (_, childPos) in children {
            propagate(through: &tree, from: childPos, inherited: passDown)
        }
    }
}
