import Kernel_Clock
public import Time

// swift-format-ignore: AmbiguousTrailingClosureOverload
extension Tests {
    /// Measure performance of an operation
    ///
    /// Runs the operation multiple times with optional warmup iterations,
    /// collecting timing data for statistical analysis.
    @discardableResult
    public static func measure<T>(
        warmup: Int = 0,
        iterations: Int = 10,
        operation: () -> T
    ) -> (result: T, measurement: Test.Benchmark.Measurement) {
        for _ in 0..<warmup {
            _ = operation()
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(iterations)
        var lastResult: T?

        for _ in 0..<iterations {
            let start = Clock::Clock.Continuous.now
            lastResult = operation()
            durations.append(Clock::Clock.Continuous.now.offset - start.offset)
        }

        guard let result = lastResult else {
            preconditionFailure("measure requires at least one iteration")
        }
        return (result, Test.Benchmark.Measurement(durations: durations))
    }

    /// Measure performance of an async operation
    @discardableResult
    public static func measure<T, E: Swift.Error>(
        warmup: Int = 0,
        iterations: Int = 10,
        operation: () async throws(E) -> T
    ) async throws(E) -> (result: T, measurement: Test.Benchmark.Measurement) {
        for _ in 0..<warmup {
            _ = try await operation()
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(iterations)
        var lastResult: T?

        for _ in 0..<iterations {
            let start = Clock::Clock.Continuous.now
            lastResult = try await operation()
            durations.append(Clock::Clock.Continuous.now.offset - start.offset)
        }

        guard let result = lastResult else {
            preconditionFailure("measure requires at least one iteration")
        }
        return (result, Test.Benchmark.Measurement(durations: durations))
    }

    /// Single-shot timing measurement
    ///
    /// The async overload below shares this name deliberately: the compiler
    /// prefers this synchronous, non-throwing candidate for a plain closure
    /// literal and falls through to the async one only when the body needs it.
    @discardableResult
    public static func time<T>(operation: () -> T) -> (result: T, duration: Swift.Duration) {
        let start = Clock::Clock.Continuous.now
        let result = operation()
        return (result, Clock::Clock.Continuous.now.offset - start.offset)
    }

    /// Single-shot timing measurement for async operations
    @discardableResult
    public static func time<T, E: Swift.Error>(
        operation: () async throws(E) -> T
    ) async throws(E) -> (result: T, duration: Swift.Duration) {
        let start = Clock::Clock.Continuous.now
        let result = try await operation()
        return (result, Clock::Clock.Continuous.now.offset - start.offset)
    }
}
