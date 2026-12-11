#if SwiftSyntax
    public import Test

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
        let location = Source.Location(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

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
        let location = Source.Location(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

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
#endif
