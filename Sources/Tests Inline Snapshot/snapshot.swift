#if SwiftSyntax
    import File_System
    public import Test

    @discardableResult
    public func snapshot<Value>(
        as strategy: Test::Test.Snapshot.Strategy<Value, Swift.String>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        redacting redactions: [Test::Test.Snapshot.Redaction<Swift.String>] = [],
        _ value: () -> Value,
        matches expected: (() -> Swift.String)? = nil,
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) -> Test::Test.Expectation {
        let effective = redactions.isEmpty ? strategy : strategy.redacting(redactions)
        let location = Source.Location(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

        if name != nil && expected != nil {
            return .record(
                failing: "Cannot combine 'named:' (file-backed) with 'matches:' (inline). Remove one.",
                sourceCode: "snapshot(as: ...)",
                at: location
            )
        }

        guard let syncSnapshot = effective.synchronous else {
            return .record(
                failing: "Strategy does not support synchronous capture. Use async snapshot.",
                sourceCode: "snapshot(as: ...)",
                at: location
            )
        }

        let actual = syncSnapshot(value())
        let mode = Test::Test.Snapshot.Configuration.resolve(recording: recording)
        let config = Test::Test.Snapshot.Configuration.current

        let failure: Swift.String? =
            if let name {
                Test::Test.Snapshot.Storage.resolve(
                    actual: actual,
                    strategy: effective,
                    name: name,
                    mode: mode,
                    filePath: filePath,
                    function: function,
                    directory: config?.directory,
                    subdirectory: config?.subdirectory
                )
            } else {
                Test::Test.Snapshot.Inline.resolve(
                    actual: actual,
                    strategy: effective,
                    expected: expected,
                    mode: mode,
                    filePath: filePath,
                    line: line,
                    column: column,
                    function: function
                )
            }

        if let failure {
            return .record(failing: failure, sourceCode: "snapshot(as: ...)", at: location)
        }
        return .record(passing: "snapshot(as: ...)", at: location)
    }

    @discardableResult
    public func snapshot<Value>(
        as strategy: Test::Test.Snapshot.Strategy<Value, Swift.String>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        redacting redactions: [Test::Test.Snapshot.Redaction<Swift.String>] = [],
        _ value: () -> Value,
        matches expected: (() -> Swift.String)? = nil,
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) async -> Test::Test.Expectation {
        let effective = redactions.isEmpty ? strategy : strategy.redacting(redactions)
        let location = Source.Location(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

        if name != nil && expected != nil {
            return .record(
                failing: "Cannot combine 'named:' (file-backed) with 'matches:' (inline). Remove one.",
                sourceCode: "snapshot(as: ...)",
                at: location
            )
        }

        let actual = await effective.capture(value())
        let mode = Test::Test.Snapshot.Configuration.resolve(recording: recording)
        let config = Test::Test.Snapshot.Configuration.current

        let failure: Swift.String? =
            if let name {
                Test::Test.Snapshot.Storage.resolve(
                    actual: actual,
                    strategy: effective,
                    name: name,
                    mode: mode,
                    filePath: filePath,
                    function: function,
                    directory: config?.directory,
                    subdirectory: config?.subdirectory
                )
            } else {
                Test::Test.Snapshot.Inline.resolve(
                    actual: actual,
                    strategy: effective,
                    expected: expected,
                    mode: mode,
                    filePath: filePath,
                    line: line,
                    column: column,
                    function: function
                )
            }

        if let failure {
            return .record(failing: failure, sourceCode: "snapshot(as: ...)", at: location)
        }
        return .record(passing: "snapshot(as: ...)", at: location)
    }

    @discardableResult
    public func snapshot<Value, Format: Sendable>(
        as strategy: Test::Test.Snapshot.Strategy<Value, Format>,
        named name: Swift.String,
        record recording: Test::Test.Snapshot.Recording? = nil,
        redacting redactions: [Test::Test.Snapshot.Redaction<Format>] = [],
        _ value: () -> Value,
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) -> Test::Test.Expectation {
        let effective = redactions.isEmpty ? strategy : strategy.redacting(redactions)
        let location = Source.Location(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

        guard let syncSnapshot = effective.synchronous else {
            return .record(
                failing: "Strategy does not support synchronous capture. Use async snapshot.",
                sourceCode: "snapshot(as: ..., named: ...)",
                at: location
            )
        }

        let actual = syncSnapshot(value())
        let mode = Test::Test.Snapshot.Configuration.resolve(recording: recording)
        let config = Test::Test.Snapshot.Configuration.current

        let failure = Test::Test.Snapshot.Storage.resolve(
            actual: actual,
            strategy: effective,
            name: name,
            mode: mode,
            filePath: filePath,
            function: function,
            directory: config?.directory,
            subdirectory: config?.subdirectory
        )

        if let failure {
            return .record(
                failing: failure,
                sourceCode: "snapshot(as: ..., named: ...)",
                at: location
            )
        }
        return .record(passing: "snapshot(as: ..., named: ...)", at: location)
    }

    @discardableResult
    public func snapshot<Value, Format: Sendable>(
        as strategy: Test::Test.Snapshot.Strategy<Value, Format>,
        named name: Swift.String,
        record recording: Test::Test.Snapshot.Recording? = nil,
        redacting redactions: [Test::Test.Snapshot.Redaction<Format>] = [],
        _ value: () -> Value,
        fileID: Swift.String = #fileID,
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) async -> Test::Test.Expectation {
        let effective = redactions.isEmpty ? strategy : strategy.redacting(redactions)
        let location = Source.Location(fileID: fileID, filePath: filePath, line: Text.Line.Number(UInt(line)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))

        let actual = await effective.capture(value())
        let mode = Test::Test.Snapshot.Configuration.resolve(recording: recording)
        let config = Test::Test.Snapshot.Configuration.current

        let failure = Test::Test.Snapshot.Storage.resolve(
            actual: actual,
            strategy: effective,
            name: name,
            mode: mode,
            filePath: filePath,
            function: function,
            directory: config?.directory,
            subdirectory: config?.subdirectory
        )

        if let failure {
            return .record(
                failing: failure,
                sourceCode: "snapshot(as: ..., named: ...)",
                at: location
            )
        }
        return .record(passing: "snapshot(as: ..., named: ...)", at: location)
    }
#endif
