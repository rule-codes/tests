import JSON
import Testing
import Tests_Test_Support

extension Test::Test.Environment.`Environment Tests` {
    @Suite struct JSON {}
}

// MARK: - JSON

extension Test::Test.Environment.`Environment Tests`.JSON {
    @Test
    func `serialize and deserialize preserves all fields`() throws {
        // `Test` here names this suite's enclosing Suite (see Test.Environment
        // Tests.swift), which shadows the top-level `Test.Test`
        // namespace, so the source type must be qualified from the module root.
        let original = Test::Test.Environment.capture()

        let json = Test::Test.Environment.serialize(original)
        let roundtripped = try Test::Test.Environment.deserialize(json)

        #expect(roundtripped.architecture == original.architecture)
        #expect(roundtripped.processors.physical == original.processors.physical)
        #expect(roundtripped.processors.logical == original.processors.logical)
        #expect(roundtripped.memoryBytes == original.memoryBytes)
        #expect(roundtripped.version.system == original.version.system)
        #expect(roundtripped.version.swift == original.version.swift)
        #expect(roundtripped.optimization.rawValue == original.optimization.rawValue)
        #expect(roundtripped.fingerprint == original.fingerprint)
    }

    @Test
    func `features roundtrip correctly`() throws {
        let original = Test::Test.Environment.capture()

        let json = Test::Test.Environment.serialize(original)
        let roundtripped = try Test::Test.Environment.deserialize(json)

        #expect(
            roundtripped.features.nonisolatedNonsendingByDefault
                == original.features.nonisolatedNonsendingByDefault
        )
        #expect(
            roundtripped.features.strictMemorySafety
                == original.features.strictMemorySafety
        )
    }

    @Test
    func `missing required key throws error`() {
        let incomplete: JSON = .object([
            ("architecture", .string("arm64"))
        ])
        #expect(throws: JSON.Error.self) {
            _ = try Test::Test.Environment.deserialize(incomplete)
        }
    }
}
