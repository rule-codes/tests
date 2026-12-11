import JSON
internal import Tree_Keyed

func _jsonToKeyedTree(
    _ value: IETF.RFC.`8259`.Value
) throws(__Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.Error) -> __Tree<
    __TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>
> {
    var tree = __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>()

    let rootPos = try tree.insert(
        _jsonLocalValue(value),
        at: __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.Insert.Position.root
    )

    var pending:
        [(
            parent: __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.Position,
            key: Swift.String,
            value: IETF.RFC.`8259`.Value
        )] = []
    _jsonAppendChildren(of: value, parent: rootPos, to: &pending)

    while let (parent, key, childValue) = pending.popLast() {
        let childPos = try tree.insert(
            _jsonLocalValue(childValue),
            at: .child(of: parent, key: key)
        )
        _jsonAppendChildren(of: childValue, parent: childPos, to: &pending)
    }

    return tree
}

private func _jsonLocalValue(_ value: IETF.RFC.`8259`.Value) -> IETF.RFC.`8259`.Value {
    switch value {
    case .object: .object(.init())
    case .array: .array(.init())
    default: value
    }
}

private func _jsonAppendChildren(
    of value: IETF.RFC.`8259`.Value,
    parent: __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.Position,
    to pending:
        inout [(
            parent: __Tree<__TreeColumn.Keyed<IETF.RFC.`8259`.Value, Swift.String>>.Position,
            key: Swift.String,
            value: IETF.RFC.`8259`.Value
        )]
) {
    switch value {
    case .object(let obj):
        for (key, childValue) in obj {
            pending.append((parent, key, childValue))
        }

    case .array(let arr):
        for (index, childValue) in arr.enumerated() {
            pending.append((parent, Swift.String(index), childValue))
        }

    default:
        break
    }
}

func _jsonDisplayValue(_ value: IETF.RFC.`8259`.Value) -> Swift.String {
    switch value {
    case .null: "null"
    case .bool(let b): "\(b)"
    case .number(let n): "\(n)"
    case .string(let s): "\"\(s)\""
    case .object: "{...}"
    case .array: "[...]"
    }
}

func _jsonIsContainer(_ value: IETF.RFC.`8259`.Value) -> Bool {
    switch value {
    case .object, .array: true
    default: false
    }
}

func _jsonFormatPath(_ path: [Swift.String]) -> Swift.String {
    guard !path.isEmpty else { return "(root)" }

    var result = ""
    for (index, segment) in path.enumerated() {
        if Int(segment) != nil {
            result += "[\(segment)]"
        } else {
            if index > 0 {
                result += "."
            }
            result += segment
        }
    }
    return result
}
