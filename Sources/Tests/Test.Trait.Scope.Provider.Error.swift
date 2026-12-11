extension Test.Trait.Scope.Provider {
    @frozen public enum Error: Swift.Error, Sendable {
        case bodyFailed(Test.Body.Error)

        case timeLimitExceeded(limit: Swift.Duration)

        case benchmarkFailed(Test.Benchmark.Error)

        case baselineMissing(
            test: Swift.String,
            path: Swift.String
        )
    }
}
