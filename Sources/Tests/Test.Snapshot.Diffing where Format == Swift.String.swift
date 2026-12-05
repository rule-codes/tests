import Byte
import JSON
public import Test
internal import Tree_Keyed

extension Test.Snapshot.Diffing where Format == Swift.String {
    /// Structural JSON diff — parses to tree, compares by key, produces semantic output.
    ///
    /// Unlike ``lines`` which compares text line-by-line, structural diffing
    /// understands JSON semantics. It identifies exactly which keys changed,
    /// were added, or were removed — independent of formatting or key ordering.
    ///
    /// ## Example Output
    ///
    /// ```
    /// 3 structural changes:
    /// + email: "alice@example.com"
    /// ~ name: "Alice" → "Bob"
    /// - phone: "555-1234"
    /// ```
    public static var json: Self {
        json()
    }

    /// Structural JSON diff with formatting options.
    ///
    /// - Parameters:
    ///   - sortKeys: Whether to sort keys in serialized output. Default: `true`.
    ///   - pretty: Whether to pretty-print serialized output. Default: `true`.
    /// - Returns: A diffing strategy that performs structural JSON comparison.
    public static func json(
        // swift-linter:disable:next bool public parameter
        // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
        sortKeys: Bool = true,
        // swift-linter:disable:next bool public parameter
        // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
        pretty: Bool = true
    ) -> Self {
        Self(
            toBytes: { $0.utf8.map(Byte.init(bitPattern:)) },
            fromBytes: { Swift.String(decoding: $0.map(\.bitPattern), as: UTF8.self) },
            diff: { old, new in
                let oldValue: IETF.RFC.`8259`.Value
                let newValue: IETF.RFC.`8259`.Value
                do throws(IETF.RFC.`8259`.Error) {
                    oldValue = try JSON.Decode.parse(old)
                    newValue = try JSON.Decode.parse(new)
                } catch {
                    return Self.lines.diff(old, new)
                }

                let oldTree: __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>
                let newTree: __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>
                do throws(__Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.Error) {
                    oldTree = try _jsonToKeyedTree(oldValue)
                    newTree = try _jsonToKeyedTree(newValue)
                } catch {
                    return Self.lines.diff(old, new)
                }
                let treeDiff = __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.diff(
                    from: oldTree,
                    to: newTree
                )

                guard !treeDiff.isEmpty else { return nil }

                let structuralOps: [Test.Snapshot.Diff.Result.Operation] =
                    treeDiff.operations.compactMap { op in
                        switch op {
                        case .added(let path, let value):
                            guard !_jsonIsContainer(value) else { return nil }
                            return .added(
                                path: _jsonFormatPath(path),
                                value: _jsonDisplayValue(value)
                            )

                        case .removed(let path, let value):
                            guard !_jsonIsContainer(value) else { return nil }
                            return .removed(
                                path: _jsonFormatPath(path),
                                value: _jsonDisplayValue(value)
                            )

                        case .modified(let path, let old, let new):
                            return .modified(
                                path: _jsonFormatPath(path),
                                old: _jsonDisplayValue(old),
                                new: _jsonDisplayValue(new)
                            )
                        }
                    }

                let lines: [Swift.String] = structuralOps.map { op in
                    switch op {
                    case .added(let path, let value):
                        "+ \(path): \(value)"

                    case .removed(let path, let value):
                        "- \(path): \(value)"

                    case .modified(let path, let old, let new):
                        "~ \(path): \(old) → \(new)"
                    }
                }

                let count = structuralOps.count
                let noun = count == 1 ? "change" : "changes"
                let summary = "\(count) structural \(noun):\n" + lines.joined(separator: "\n")

                return Test.Snapshot.Diff.Result(
                    summary: summary,
                    structuralOperations: structuralOps
                )
            }
        )
    }
}

extension Test.Snapshot.Diffing where Format == Swift.String {
    @available(*, deprecated, renamed: "json")
    public static var structuralJSON: Self {
        json
    }

    @available(*, deprecated, renamed: "json(sortKeys:pretty:)")
    public static func structuralJSON(
        sortKeys: Bool = true,
        pretty: Bool = true
    ) -> Self {
        json(sortKeys: sortKeys, pretty: pretty)
    }
}
