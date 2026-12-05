extension Test.Trait.Scope.Provider {
    /// Errors thrown during scope-provided test execution.
    public enum Error: Swift.Error, Sendable {
        /// The test body threw an error.
        case bodyFailed(Test.Body.Error)

        /// Test exceeded its configured time limit.
        case timeLimitExceeded(limit: Swift.Duration)

        /// A benchmark operation failed.
        case benchmarkFailed(Test.Benchmark.Error)

        /// No stored baseline exists and recording mode is `.never`.
        case baselineMissing(
            test: Swift.String,
            path: Swift.String
        )
    }
}
