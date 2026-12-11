public import Cardinal
import Formatter
import Kernel
public import Test
import Time

private let durationFormat = Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())

extension Test.Benchmark {
    @discardableResult
    public static func measure<E: Swift.Error>(
        iterations: Cardinal = 10,
        warmup: Cardinal = 0,
        name: Swift.String? = nil,
        threshold: Swift.Duration? = nil,
        metric: Metric = .median,
        _ body: () throws(E) -> Void
    ) throws(E) -> Measurement {
        for _ in 0..<Int(clamping: warmup) {
            try body()
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(Int(clamping: iterations))

        for _ in 0..<Int(clamping: iterations) {
            let start = Clock::Clock.Continuous.now
            try body()
            durations.append(Clock::Clock.Continuous.now.offset - start.offset)
        }

        let measurement = Measurement(durations: durations)

        let displayName = name ?? "Benchmark"
        printPerformance(displayName, measurement)

        if let threshold {
            let actualMetric = metric.extract(from: measurement)
            if actualMetric > threshold {
                print(
                    """
                    ⚠️ Performance threshold exceeded in '\(displayName)':
                    Expected \(metric): < \(threshold.formatted(durationFormat))
                    Actual \(metric): \(actualMetric.formatted(durationFormat))
                    """
                )
            }
        }

        return measurement
    }

    @discardableResult
    public static func measure<E: Swift.Error>(
        iterations: Cardinal = 10,
        warmup: Cardinal = 0,
        name: Swift.String? = nil,
        threshold: Swift.Duration? = nil,
        metric: Metric = .median,
        _ body: () async throws(E) -> Void
    ) async throws(E) -> Measurement {
        for _ in 0..<Int(clamping: warmup) {
            try await body()
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(Int(clamping: iterations))

        for _ in 0..<Int(clamping: iterations) {
            let start = Clock::Clock.Continuous.now
            try await body()
            durations.append(Clock::Clock.Continuous.now.offset - start.offset)
        }

        let measurement = Measurement(durations: durations)

        let displayName = name ?? "Benchmark"
        printPerformance(displayName, measurement)

        if let threshold {
            let actualMetric = metric.extract(from: measurement)
            if actualMetric > threshold {
                print(
                    """
                    ⚠️ Performance threshold exceeded in '\(displayName)':
                    Expected \(metric): < \(threshold.formatted(durationFormat))
                    Actual \(metric): \(actualMetric.formatted(durationFormat))
                    """
                )
            }
        }

        return measurement
    }

    @usableFromInline
    static func printPerformance(_ name: Swift.String, _ measurement: Measurement) {
        print(
            """
            ⏱️ \(name)
               Iterations: \(measurement.durations.count)
               Min:        \(measurement.min.formatted(durationFormat))
               Median:     \(measurement.median.formatted(durationFormat))
               Mean:       \(measurement.mean.formatted(durationFormat))
               p95:        \(measurement.p95.formatted(durationFormat))
               p99:        \(measurement.p99.formatted(durationFormat))
               Max:        \(measurement.max.formatted(durationFormat))
               StdDev:     \(measurement.deviation.standard.formatted(durationFormat))
            """
        )
    }
}

extension Test.Benchmark {
    @available(*, deprecated, message: "iterations: and warmup: are Cardinal")
    @_disfavoredOverload
    @discardableResult
    public static func measure<E: Swift.Error, Iterations: BinaryInteger, Warmup: BinaryInteger>(
        iterations: Iterations? = Int?.none,
        warmup: Warmup? = Int?.none,
        name: Swift.String? = nil,
        threshold: Swift.Duration? = nil,
        metric: Metric = .median,
        _ body: () throws(E) -> Void
    ) throws(E) -> Measurement {
        try measure(
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            name: name,
            threshold: threshold,
            metric: metric,
            body
        )
    }

    @available(*, deprecated, message: "iterations: and warmup: are Cardinal")
    @_disfavoredOverload
    @discardableResult
    public static func measure<E: Swift.Error, Iterations: BinaryInteger, Warmup: BinaryInteger>(
        iterations: Iterations? = Int?.none,
        warmup: Warmup? = Int?.none,
        name: Swift.String? = nil,
        threshold: Swift.Duration? = nil,
        metric: Metric = .median,
        _ body: () async throws(E) -> Void
    ) async throws(E) -> Measurement {
        try await measure(
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            name: name,
            threshold: threshold,
            metric: metric,
            body
        )
    }
}
