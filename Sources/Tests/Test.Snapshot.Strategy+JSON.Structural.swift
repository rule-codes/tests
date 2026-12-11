public import JSON
public import Test

extension Test.Snapshot.Strategy where Value: JSON.Serializable & Sendable, Format == Swift.String {
    public static var structural: Self {
        structural()
    }

    public static func structural(
        // swift-linter:disable:next bool public parameter
        // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
        pretty: Bool = true,
        // swift-linter:disable:next bool public parameter
        // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
        sortKeys: Bool = true
    ) -> Self {
        Test.Snapshot.Strategy(
            pathExtension: "json",
            diffing: .json(sortKeys: sortKeys, pretty: pretty),
            snapshot: { value in
                value.json.serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved)
            }
        )
    }
}

extension Test.Snapshot.Strategy where Value == JSON, Format == Swift.String {
    public static var structural: Self {
        structural()
    }

    public static func structural(
        // swift-linter:disable:next bool public parameter
        // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
        pretty: Bool = true,
        // swift-linter:disable:next bool public parameter
        // REASON: the flags are those of JSON.serialize(pretty:sortKeys:) on json's main; they follow json's JSON.Layout and JSON.Order when that branch lands.
        sortKeys: Bool = true
    ) -> Self {
        Test.Snapshot.Strategy(
            pathExtension: "json",
            diffing: .json(sortKeys: sortKeys, pretty: pretty),
            snapshot: { json in
                json.serialize(layout: pretty ? .indented : .compacted, keys: sortKeys ? .sorted : .preserved)
            }
        )
    }
}
