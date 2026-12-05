#if SwiftSyntax
    public import Test

    /// Asserts that a value matches all facets of a faceted snapshot.
    ///
    /// The primary strategy asserts against a file-based reference snapshot.
    /// Each facet asserts against either an inline expected value (if provided
    /// in `matches`) or a file-based reference with a `.facetName` suffix.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let faceted = Test.Snapshot.Faceted<Document>(
    ///     primary: .fullHTML,
    ///     facets: [
    ///         ("text", .textContent),
    ///         ("links", .linkList),
    ///     ]
    /// )
    ///
    /// snapshot(
    ///     of: document,
    ///     as: faceted,
    ///     matches: [
    ///         "text": { "Hello, World!" },
    ///     ]
    /// )
    /// ```
    ///
    /// - Parameters:
    ///   - value: The value to snapshot.
    ///   - faceted: The faceted snapshot configuration.
    ///   - name: Optional base name for the snapshot files.
    ///   - recording: Recording mode override.
    ///   - matches: Inline expected values keyed by facet name.
    ///   - fileID: Source file ID (captured automatically).
    ///   - filePath: Source path (captured automatically).
    ///   - line: Source line (captured automatically).
    ///   - column: Source column (captured automatically).
    ///   - function: Test function name (captured automatically).
    /// - Returns: The snapshot expectation result.
    @discardableResult
    public func snapshot<Value: Sendable>(
        of value: Value,
        as faceted: Test::Test.Snapshot.Faceted<Value>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        matches: [Swift.String: () -> Swift.String] = [:],
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) -> Test::Test.Expectation {
        let location = Source.Location.init(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

        if let failure = verify(
            of: value,
            as: faceted,
            named: name,
            record: recording,
            matches: matches,
            filePath: filePath,
            line: line,
            column: column,
            function: function
        ) {
            return .record(
                failing: failure,
                sourceCode: "snapshot(of: ..., as: ...)",
                at: location
            )
        }

        return .record(
            passing: "snapshot(of: ..., as: ...)",
            at: location
        )
    }

    /// Asserts that a value matches all facets of a faceted snapshot (async variant).
    ///
    /// - Parameters:
    ///   - value: The value to snapshot.
    ///   - faceted: The faceted snapshot configuration.
    ///   - name: Optional base name for the snapshot files.
    ///   - recording: Recording mode override.
    ///   - matches: Inline expected values keyed by facet name.
    ///   - fileID: Source file ID (captured automatically).
    ///   - filePath: Source path (captured automatically).
    ///   - line: Source line (captured automatically).
    ///   - column: Source column (captured automatically).
    ///   - function: Test function name (captured automatically).
    /// - Returns: The snapshot expectation result.
    @discardableResult
    public func snapshot<Value: Sendable>(
        of value: Value,
        as faceted: Test::Test.Snapshot.Faceted<Value>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        matches: [Swift.String: () -> Swift.String] = [:],
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) async -> Test::Test.Expectation {
        let location = Source.Location.init(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

        if let failure = await verify(
            of: value,
            as: faceted,
            named: name,
            record: recording,
            matches: matches,
            filePath: filePath,
            line: line,
            column: column,
            function: function
        ) {
            return .record(
                failing: failure,
                sourceCode: "snapshot(of: ..., as: ...)",
                at: location
            )
        }

        return .record(
            passing: "snapshot(of: ..., as: ...)",
            at: location
        )
    }

    @available(*, deprecated, renamed: "snapshot(of:as:named:record:matches:fileID:filePath:line:column:function:)")
    @discardableResult
    public func assertFacetedSnapshot<Value: Sendable>(
        of value: Value,
        as faceted: Test::Test.Snapshot.Faceted<Value>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        matches: [Swift.String: () -> Swift.String] = [:],
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) -> Test::Test.Expectation {
        snapshot(
            of: value,
            as: faceted,
            named: name,
            record: recording,
            matches: matches,
            fileID: fileID,
            filePath: filePath,
            line: line,
            column: column,
            function: function
        )
    }

    @available(*, deprecated, renamed: "snapshot(of:as:named:record:matches:fileID:filePath:line:column:function:)")
    @discardableResult
    public func assertFacetedSnapshot<Value: Sendable>(
        of value: Value,
        as faceted: Test::Test.Snapshot.Faceted<Value>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        matches: [Swift.String: () -> Swift.String] = [:],
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) async -> Test::Test.Expectation {
        await snapshot(
            of: value,
            as: faceted,
            named: name,
            record: recording,
            matches: matches,
            fileID: fileID,
            filePath: filePath,
            line: line,
            column: column,
            function: function
        )
    }
#endif
