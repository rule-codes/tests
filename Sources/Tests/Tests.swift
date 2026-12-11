public import Cardinal
import Kernel
import Time

@frozen public enum Tests {}

extension Tests {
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

    @discardableResult
    public static func time<T>(operation: () -> T) -> (result: T, duration: Swift.Duration) {
        let start = Clock::Clock.Continuous.now
        let result = operation()
        return (result, Clock::Clock.Continuous.now.offset - start.offset)
    }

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
