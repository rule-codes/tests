#if SwiftSyntax
    public import Test

    public func verify<Value: Sendable>(
        of value: Value,
        as faceted: Test::Test.Snapshot.Faceted<Value>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        matches: [Swift.String: () -> Swift.String] = [:],
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) -> Swift.String? {
        let mode = Test::Test.Snapshot.Configuration.resolve(recording: recording)

        guard let syncSnapshot = faceted.primary.synchronous else {
            return "[primary] Strategy does not support synchronous capture."
        }
        let primaryActual = syncSnapshot(value)
        let primaryName = name ?? "primary"

        if let failure = Test::Test.Snapshot.Storage.resolve(
            actual: primaryActual,
            strategy: faceted.primary,
            name: primaryName,
            mode: mode,
            filePath: filePath,
            function: function
        ) {
            return "[primary] \(failure)"
        }

        for (facetName, facetStrategy) in faceted.facets {
            guard let syncFacet = facetStrategy.synchronous else {
                return "[\(facetName)] Strategy does not support synchronous capture."
            }
            let facetActual = syncFacet(value)

            if let expectedClosure = matches[facetName] {
                if let failure = Test::Test.Snapshot.Inline.resolve(
                    actual: facetActual,
                    strategy: facetStrategy,
                    expected: expectedClosure,
                    mode: mode,
                    filePath: filePath,
                    line: line,
                    column: column,
                    function: function
                ) {
                    return "[\(facetName)] \(failure)"
                }
            } else {
                let facetFullName = name.map { "\($0).\(facetName)" } ?? facetName
                if let failure = Test::Test.Snapshot.Storage.resolve(
                    actual: facetActual,
                    strategy: facetStrategy,
                    name: facetFullName,
                    mode: mode,
                    filePath: filePath,
                    function: function
                ) {
                    return "[\(facetName)] \(failure)"
                }
            }
        }

        return nil
    }

    public func verify<Value: Sendable>(
        of value: Value,
        as faceted: Test::Test.Snapshot.Faceted<Value>,
        named name: Swift.String? = nil,
        record recording: Test::Test.Snapshot.Recording? = nil,
        matches: [Swift.String: () -> Swift.String] = [:],
        filePath: Swift.String = #filePath,
        line: Int = #line,
        column: Int = #column,
        function: Swift.String = #function
    ) async -> Swift.String? {
        let mode = Test::Test.Snapshot.Configuration.resolve(recording: recording)

        let primaryActual = await faceted.primary.capture(value)
        let primaryName = name ?? "primary"

        if let failure = Test::Test.Snapshot.Storage.resolve(
            actual: primaryActual,
            strategy: faceted.primary,
            name: primaryName,
            mode: mode,
            filePath: filePath,
            function: function
        ) {
            return "[primary] \(failure)"
        }

        for (facetName, facetStrategy) in faceted.facets {
            let facetActual = await facetStrategy.capture(value)

            if let expectedClosure = matches[facetName] {
                if let failure = Test::Test.Snapshot.Inline.resolve(
                    actual: facetActual,
                    strategy: facetStrategy,
                    expected: expectedClosure,
                    mode: mode,
                    filePath: filePath,
                    line: line,
                    column: column,
                    function: function
                ) {
                    return "[\(facetName)] \(failure)"
                }
            } else {
                let facetFullName = name.map { "\($0).\(facetName)" } ?? facetName
                if let failure = Test::Test.Snapshot.Storage.resolve(
                    actual: facetActual,
                    strategy: facetStrategy,
                    name: facetFullName,
                    mode: mode,
                    filePath: filePath,
                    function: function
                ) {
                    return "[\(facetName)] \(failure)"
                }
            }
        }

        return nil
    }
#endif
