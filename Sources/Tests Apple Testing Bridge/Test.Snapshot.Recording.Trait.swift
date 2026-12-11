#if canImport(Testing)
    public import Test
    public import Testing
    import Dependency

    extension Test::Test.Snapshot.Recording {
        @frozen public struct Trait: Testing.SuiteTrait, Testing.TestTrait, Sendable {
            public let recording: Test::Test.Snapshot.Recording
        }
    }

    extension Test::Test.Snapshot.Recording.Trait {
        public var isRecursive: Bool { true }
    }

    extension Test::Test.Snapshot.Recording.Trait: Testing.TestScoping {
        @concurrent
        public func provideScope(
            for test: Testing.Test,
            testCase: Testing.Test.Case?,
            performing function: @Sendable @concurrent () async throws -> Void
        ) async throws {
            let config = Test::Test.Snapshot.Configuration(recording: recording)
            try await Dependency.Scope.with(
                { $0[Test::Test.Snapshot.Configuration.Key.self] = config },
                operation: function
            )
        }
    }

    extension Testing.Trait where Self == Test::Test.Snapshot.Recording.Trait {
        public static func snapshots(
            record recording: Test::Test.Snapshot.Recording
        ) -> Self {
            Test::Test.Snapshot.Recording.Trait(recording: recording)
        }
    }
#endif
