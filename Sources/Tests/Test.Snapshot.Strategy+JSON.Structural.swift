public import JSON
public import Test

extension Test.Snapshot.Strategy where Value: JSON.Serializable & Sendable, Format == Swift.String {
    /// JSON strategy with structural diffing.
    ///
    /// Serializes values using `JSON.Serializable` and compares using
    /// tree-aware structural diffing instead of line-based comparison.
    /// Produces semantic diff output showing exactly which keys changed.
    ///
    /// ## Example
    ///
    /// ```swift
    /// assertSnapshot(capturing: user, as: .structuralJSON)
    /// ```
    ///
    /// ## Diff Output
    ///
    /// ```
    /// 2 structural changes:
    /// ~ name: "Alice" → "Bob"
    /// + email: "alice@example.com"
    /// ```
    ///
    /// File extension: `.json`
    public static var structural: Self {
        structural()
    }

    /// JSON strategy with structural diffing and custom formatting.
    ///
    /// - Parameters:
    ///   - pretty: Whether to pretty-print the serialized output.
    ///   - sortKeys: Whether to sort keys alphabetically.
    /// - Returns: A JSON strategy using structural diffing.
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
    /// JSON strategy with structural diffing for raw `JSON` values.
    ///
    /// File extension: `.json`
    public static var structural: Self {
        structural()
    }

    /// JSON strategy with structural diffing for raw `JSON` values.
    ///
    /// - Parameters:
    ///   - pretty: Whether to pretty-print the serialized output.
    ///   - sortKeys: Whether to sort keys alphabetically.
    /// - Returns: A JSON strategy using structural diffing.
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

extension Test.Snapshot.Strategy where Value: JSON.Serializable & Sendable, Format == Swift.String {
    @available(*, deprecated, renamed: "structural")
    public static var structuralJSON: Self {
        structural
    }

    @available(*, deprecated, renamed: "structural(pretty:sortKeys:)")
    public static func structuralJSON(
        pretty: Bool = true,
        sortKeys: Bool = true
    ) -> Self {
        structural(pretty: pretty, sortKeys: sortKeys)
    }
}

extension Test.Snapshot.Strategy where Value == JSON, Format == Swift.String {
    @available(*, deprecated, renamed: "structural")
    public static var structuralJSON: Self {
        structural
    }

    @available(*, deprecated, renamed: "structural(pretty:sortKeys:)")
    public static func structuralJSON(
        pretty: Bool = true,
        sortKeys: Bool = true
    ) -> Self {
        structural(pretty: pretty, sortKeys: sortKeys)
    }
}
