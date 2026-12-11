public import Cardinal
import Kernel
import Test

extension Tests {
    @frozen public enum Complexity {}
}

extension Tests.Complexity {
    @discardableResult
    public static func analyze<E: Swift.Error>(
        sizes: [Int],
        warmup: Cardinal = 2,
        iterations: Cardinal = 10,
        metric: Sample.Metric = .median,
        policy: Policy = .default,
        baselineKey: Swift.String? = nil,
        diagnostic output: Diagnostic.Output = .printed,
        operation: (Int) throws(E) -> Void
    ) throws(E) -> Diagnostic {
        let points = try _measure(
            sizes: sizes,
            warmup: Int(clamping: warmup),
            iterations: Int(clamping: iterations),
            metric: metric,
            operation: operation
        )

        return _finalize(
            points: points,
            metric: metric,
            policy: policy,
            baselineKey: baselineKey,
            printDiagnostic: output == .printed
        )
    }

    @discardableResult
    public static func analyze<E: Swift.Error>(
        sizes: [Int],
        warmup: Cardinal = 2,
        iterations: Cardinal = 10,
        metric: Sample.Metric = .median,
        policy: Policy = .default,
        baselineKey: Swift.String? = nil,
        diagnostic output: Diagnostic.Output = .printed,
        operation: (Int) async throws(E) -> Void
    ) async throws(E) -> Diagnostic {
        let points = try await _measureAsync(
            sizes: sizes,
            warmup: Int(clamping: warmup),
            iterations: Int(clamping: iterations),
            metric: metric,
            operation: operation
        )

        return _finalize(
            points: points,
            metric: metric,
            policy: policy,
            baselineKey: baselineKey,
            printDiagnostic: output == .printed
        )
    }
}

extension Tests.Complexity {
    private static func _finalize(
        points: [(size: Int, metric: Swift.Duration)],
        metric: Sample.Metric,
        policy: Policy,
        baselineKey: Swift.String?,
        printDiagnostic: Bool
    ) -> Diagnostic {
        let evidence = Test.Benchmark.Complexity.evidence(
            from: points,
            classes: policy.candidates
        )

        let result = classify(evidence, under: policy)

        var diagnostic = Diagnostic(
            result: result,
            points: points,
            metric: metric,
            policy: policy
        )

        _handleBaseline(key: baselineKey, result: result, diagnostic: &diagnostic)

        if printDiagnostic {
            print(diagnostic.formatted())
        }

        return diagnostic
    }
}

extension Tests.Complexity {
    private static func _measure<E: Swift.Error>(
        sizes: [Int],
        warmup: Int,
        iterations: Int,
        metric: Sample.Metric,
        operation: (Int) throws(E) -> Void
    ) throws(E) -> [(size: Int, metric: Swift.Duration)] {
        var points: [(size: Int, metric: Swift.Duration)] = []
        points.reserveCapacity(sizes.count)

        for size in sizes.sorted() {
            for _ in 0..<warmup {
                try operation(size)
            }

            var durations: [Swift.Duration] = []
            durations.reserveCapacity(iterations)
            for _ in 0..<iterations {
                let start = Clock::Clock.Continuous.now
                try operation(size)
                durations.append(Clock::Clock.Continuous.now.offset - start.offset)
            }

            let measurement = Test.Benchmark.Measurement(durations: durations)
            let value = metric.extract(from: measurement)
            points.append((size: size, metric: value))
        }

        return points
    }

    private static func _measureAsync<E: Swift.Error>(
        sizes: [Int],
        warmup: Int,
        iterations: Int,
        metric: Sample.Metric,
        operation: (Int) async throws(E) -> Void
    ) async throws(E) -> [(size: Int, metric: Swift.Duration)] {
        var points: [(size: Int, metric: Swift.Duration)] = []
        points.reserveCapacity(sizes.count)

        for size in sizes.sorted() {
            for _ in 0..<warmup {
                try await operation(size)
            }

            var durations: [Swift.Duration] = []
            durations.reserveCapacity(iterations)
            for _ in 0..<iterations {
                let start = Clock::Clock.Continuous.now
                try await operation(size)
                durations.append(Clock::Clock.Continuous.now.offset - start.offset)
            }

            let measurement = Test.Benchmark.Measurement(durations: durations)
            let value = metric.extract(from: measurement)
            points.append((size: size, metric: value))
        }

        return points
    }
}

extension Tests.Complexity {
    private static func _handleBaseline(
        key: Swift.String?,
        result: Result,
        diagnostic: inout Diagnostic
    ) {
        guard let key else { return }

        let path = Baseline.path(key: key)
        let recording = Tests.Baseline.Recording.current

        let previous = Baseline.load(at: path)

        if let previous {
            let current = Baseline(result: result)
            diagnostic.baselineComparison = Baseline.Comparison(
                previous: previous,
                current: current
            )
        }

        let shouldSave: Bool
        switch recording {
        case .all:
            shouldSave = true

        case .normal:
            shouldSave = previous == nil

        case .never:
            shouldSave = false
        }

        if shouldSave {
            let current = Baseline(result: result)
            do throws(Tests.Baseline.Storage.Error) {
                try current.save(to: path)
            } catch {
            }
        }
    }
}

extension Tests.Complexity {
    public static func sizes(
        from: Cardinal,
        through: Cardinal
    ) -> [Int] {
        sizes(from: from, through: through, factor: 10)
    }

    public static func sizes(
        from: Cardinal,
        through: Cardinal,
        factor: some BinaryInteger
    ) -> [Int] {
        let from = Int(clamping: from)
        let through = Int(clamping: through)
        let factor = Int(clamping: factor)
        precondition(from > 0, "Starting size must be positive")
        precondition(through >= from, "End size must be >= start size")
        precondition(factor >= 2, "Factor must be >= 2")

        var result: [Int] = []
        var current = from
        while current <= through {
            result.append(current)
            let next = current.multipliedReportingOverflow(by: factor)
            if next.overflow { break }
            current = next.partialValue
        }
        return result
    }
}

extension Tests.Complexity {
    @available(*, deprecated, message: "from: and through: are Cardinal, and factor: is any BinaryInteger")
    @_disfavoredOverload
    public static func sizes<From: BinaryInteger, Through: BinaryInteger>(
        from: From,
        through: Through,
        factor: Int = 10
    ) -> [Int] {
        sizes(
            from: Cardinal(UInt(clamping: from)),
            through: Cardinal(UInt(clamping: through)),
            factor: factor
        )
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal, and printDiagnostic: is diagnostic: .printed or .unprinted")
    @_disfavoredOverload
    @discardableResult
    public static func analyze<E: Swift.Error, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        sizes: [Int],
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        metric: Sample.Metric = .median,
        policy: Policy = .default,
        baselineKey: Swift.String? = nil,
        printDiagnostic: Bool = true,
        operation: (Int) throws(E) -> Void
    ) throws(E) -> Diagnostic {
        try analyze(
            sizes: sizes,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 2,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            metric: metric,
            policy: policy,
            baselineKey: baselineKey,
            diagnostic: printDiagnostic ? .printed : .unprinted,
            operation: operation
        )
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal, and printDiagnostic: is diagnostic: .printed or .unprinted")
    @_disfavoredOverload
    @discardableResult
    public static func analyze<E: Swift.Error, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        sizes: [Int],
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        metric: Sample.Metric = .median,
        policy: Policy = .default,
        baselineKey: Swift.String? = nil,
        printDiagnostic: Bool = true,
        operation: (Int) async throws(E) -> Void
    ) async throws(E) -> Diagnostic {
        try await analyze(
            sizes: sizes,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 2,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            metric: metric,
            policy: policy,
            baselineKey: baselineKey,
            diagnostic: printDiagnostic ? .printed : .unprinted,
            operation: operation
        )
    }
}
