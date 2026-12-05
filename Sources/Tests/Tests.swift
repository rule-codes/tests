public import Cardinal
import Kernel_Clock
public import Time

/// Namespace for performance testing utilities integrated with Swift Testing.
public enum Tests {}

extension Tests {
    /// Assert that an operation completes within a duration threshold
    ///
    /// Example:
    /// ```swift
    /// try Tests.expect(lessThan: .milliseconds(100)) {
    ///     numbers.sum()
    /// }
    /// ```
    @discardableResult
    public static func expect<T>(
        lessThan threshold: Swift.Duration,
        warmup: Cardinal = 0,
        iterations: Cardinal = 10,
        metric: Test.Benchmark.Metric = .median,
        operation: () -> T
    ) throws(Self.Error) -> (result: T, measurement: Test.Benchmark.Measurement) {
        let (result, measurement) = measure(
            warmup: warmup,
            iterations: iterations,
            operation: operation
        )

        let actualDuration = metric.extract(from: measurement)

        guard actualDuration <= threshold else {
            throw Self.Error.benchmarkFailed(
                .thresholdExceeded(
                    test: "",
                    metric: metric,
                    expected: threshold,
                    actual: actualDuration
                )
            )
        }

        return (result, measurement)
    }

    /// Assert that an async operation completes within a duration threshold.
    ///
    /// The operation must be non-throwing (symmetric with the sync overload).
    /// If benchmarking a throwing operation, handle errors inside the closure.
    @discardableResult
    public static func expect<T>(
        lessThan threshold: Swift.Duration,
        warmup: Cardinal = 0,
        iterations: Cardinal = 10,
        metric: Test.Benchmark.Metric = .median,
        operation: () async -> T
    ) async throws(Self.Error) -> (result: T, measurement: Test.Benchmark.Measurement) {
        let (result, measurement) = await measure(
            warmup: warmup,
            iterations: iterations,
            operation: operation
        )

        let actualDuration = metric.extract(from: measurement)

        guard actualDuration <= threshold else {
            throw Self.Error.benchmarkFailed(
                .thresholdExceeded(
                    test: "",
                    metric: metric,
                    expected: threshold,
                    actual: actualDuration
                )
            )
        }

        return (result, measurement)
    }
}

extension Tests {
    /// Performance regression detector
    ///
    /// Compares current performance against a baseline with tolerance.
    ///
    /// Example:
    /// ```swift
    /// let baseline = Test.Benchmark.Measurement(durations: [.milliseconds(10)])
    /// let (result, measurement) = Tests.measure { operation() }
    ///
    /// try Tests.expect(
    ///     current: measurement,
    ///     baseline: baseline,
    ///     tolerance: 0.10  // 10% regression allowed
    /// )
    /// ```
    public static func expect(
        current: Test.Benchmark.Measurement,
        baseline: Test.Benchmark.Measurement,
        tolerance: Double = 0.10,
        metric: Test.Benchmark.Metric = .median
    ) throws(Self.Error) {
        let comparison = Self.Comparison(
            name: "",
            current: current,
            baseline: baseline,
            metric: metric
        )

        guard comparison.change <= tolerance else {
            throw Self.Error.benchmarkFailed(
                .regressionDetected(
                    test: "",
                    metric: metric,
                    baseline: comparison.values.baseline,
                    current: comparison.values.current,
                    regression: comparison.change,
                    tolerance: tolerance
                )
            )
        }
    }
}

// swift-format-ignore: AmbiguousTrailingClosureOverload
extension Tests {
    /// Measure performance of an operation
    ///
    /// Runs the operation multiple times with optional warmup iterations,
    /// collecting timing data for statistical analysis.
    @discardableResult
    public static func measure<T>(
        warmup: Cardinal = 0,
        iterations: Cardinal = 10,
        operation: () -> T
    ) -> (result: T, measurement: Test.Benchmark.Measurement) {
        for _ in 0..<Int(clamping: warmup) {
            _ = operation()
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(Int(clamping: iterations))
        var lastResult: T?

        for _ in 0..<Int(clamping: iterations) {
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
        warmup: Cardinal = 0,
        iterations: Cardinal = 10,
        operation: () async throws(E) -> T
    ) async throws(E) -> (result: T, measurement: Test.Benchmark.Measurement) {
        for _ in 0..<Int(clamping: warmup) {
            _ = try await operation()
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(Int(clamping: iterations))
        var lastResult: T?

        for _ in 0..<Int(clamping: iterations) {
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

extension Tests {
    @available(*, deprecated, renamed: "expect(current:baseline:tolerance:metric:)")
    public static func expectNoRegression(
        current: Test.Benchmark.Measurement,
        baseline: Test.Benchmark.Measurement,
        tolerance: Double = 0.10,
        metric: Test.Benchmark.Metric = .median
    ) throws(Self.Error) {
        try expect(current: current, baseline: baseline, tolerance: tolerance, metric: metric)
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal")
    @_disfavoredOverload
    @discardableResult
    public static func expect<T, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        lessThan threshold: Swift.Duration,
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        metric: Test.Benchmark.Metric = .median,
        operation: () -> T
    ) throws(Self.Error) -> (result: T, measurement: Test.Benchmark.Measurement) {
        try expect(
            lessThan: threshold,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            metric: metric,
            operation: operation
        )
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal")
    @_disfavoredOverload
    @discardableResult
    public static func expect<T, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        lessThan threshold: Swift.Duration,
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        metric: Test.Benchmark.Metric = .median,
        operation: () async -> T
    ) async throws(Self.Error) -> (result: T, measurement: Test.Benchmark.Measurement) {
        try await expect(
            lessThan: threshold,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            metric: metric,
            operation: operation
        )
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal")
    @_disfavoredOverload
    @discardableResult
    public static func measure<T, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        operation: () -> T
    ) -> (result: T, measurement: Test.Benchmark.Measurement) {
        measure(
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            operation: operation
        )
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal")
    @_disfavoredOverload
    @discardableResult
    public static func measure<T, E: Swift.Error, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        operation: () async throws(E) -> T
    ) async throws(E) -> (result: T, measurement: Test.Benchmark.Measurement) {
        try await measure(
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            operation: operation
        )
    }
}
