public import JSON
public import Test

extension Test.Snapshot.Strategy where Value: JSON.Serializable & Sendable, Format == String {
    public static var json: Self {
        Test.Snapshot.Strategy(
            pathExtension: "json",
            diffing: Test.Snapshot.Diffing.lines,
            snapshot: { value in
                value.json.serialize(layout: .indented, keys: .sorted)
            }
        )
    }

    // swift-linter:disable:next bool public parameter
    // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
    public static func json(pretty: Bool = true, sortKeys: Bool = true) -> Self {
        Test.Snapshot.Strategy(
            pathExtension: "json",
            diffing: Test.Snapshot.Diffing.lines,
            snapshot: { value in
                value.json.serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved)
            }
        )
    }
}

extension Test.Snapshot.Strategy where Value == JSON, Format == String {
    public static var json: Self {
        Test.Snapshot.Strategy(
            pathExtension: "json",
            diffing: Test.Snapshot.Diffing.lines,
            snapshot: { json in
                json.serialize(layout: .indented, keys: .sorted)
            }
        )
    }

    // swift-linter:disable:next bool public parameter
    // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
    public static func json(pretty: Bool = true, sortKeys: Bool = true) -> Self {
        Test.Snapshot.Strategy(
            pathExtension: "json",
            diffing: Test.Snapshot.Diffing.lines,
            snapshot: { json in
                json.serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved)
            }
        )
    }
}
