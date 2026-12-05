public import Cardinal
import Kernel_Clock
import Test

extension Tests {
    /// Namespace for empirical complexity analysis.
    ///
    /// Provides the policy layer for complexity deduction. Given raw
    /// ``Test/Benchmark/Complexity/Evidence`` produced by the primitives
    /// layer, this namespace applies thresholds, confidence mapping, and
    /// compatibility semantics to produce an interpreted ``Result``.
    ///
    /// Two primary use cases:
    ///
    /// - **Exploratory**: "What complexity does this function appear to have?"
    ///   ```swift
    ///   let result = try Tests.Complexity.analyze(sizes: [...]) { n in ... }
    ///   print(result.evidence.exponent.value) // effective exponent k
    ///   ```
    ///
    /// - **Contractual**: "This function should remain no worse than linearithmic."
    ///   ```swift
    ///   let result = try Tests.Complexity.analyze(sizes: [...]) { n in ... }
    ///   #expect(result.isNoWorseThan(.linearithmic))
    ///   ```
    public enum Complexity {}
}

extension Tests.Complexity {
    /// Analyzes the empirical complexity of an operation.
    ///
    /// Measures execution time at each input size, constructs analytical
    /// evidence via L1 fitting, and applies policy-based classification.
    /// Returns a ``Diagnostic`` containing the ``Result`` and all
    /// measurement data needed for human or machine interpretation.
    ///
    /// The operation closure receives the input size and should perform
    /// the workload under test. The framework measures **total** execution
    /// time of the closure (total-work semantics). If you want per-operation
    /// complexity, structure the closure accordingly.
    ///
    /// ```swift
    /// @Test(.serialized)
    /// func sortIsNLogN() async throws {
    ///     let diagnostic = try Tests.Complexity.analyze(
    ///         sizes: [1_000, 10_000, 100_000, 1_000_000]
    ///     ) { n in
    ///         var array = (0..<n).map { _ in Int.random(in: 0..<n) }
    ///         array.sort()
    ///     }
    ///     #expect(diagnostic.result.isCompatible(with: .linearithmic))
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - sizes: Input sizes to measure at. Should span >= 2 orders of magnitude.
    ///   - warmup: Warmup iterations per size point (not timed).
    ///   - iterations: Timed iterations per size point.
    ///   - metric: Which statistic represents each size point (default: median).
    ///   - policy: Classification thresholds.
    ///   - baselineKey: Optional key for baseline storage. When provided,
    ///     loads the previous baseline, compares, and saves the current result.
    ///   - output: Whether the diagnostic is printed to the console (default: `.printed`).
    ///   - operation: The workload to measure. Receives the input size.
    /// - Returns: A ``Diagnostic`` containing the ``Result`` and measurement data.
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

    /// Async variant for async workloads.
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
    /// Generates a geometric sequence of input sizes.
    ///
    /// Produces sizes starting at `from`, multiplied by `factor` at each
    /// step, up to and including `through`. The result is deterministic
    /// and always includes the endpoint if it's reachable.
    ///
    /// ```swift
    /// Tests.Complexity.sizes(from: 100, through: 1_000_000)
    /// // [100, 1_000, 10_000, 100_000, 1_000_000]
    ///
    /// Tests.Complexity.sizes(from: 1_024, through: 1_048_576, factor: 4)
    /// // [1_024, 4_096, 16_384, 65_536, 262_144, 1_048_576]
    /// ```
    ///
    /// - Parameters:
    ///   - from: Starting size (must be > 0).
    ///   - through: Maximum size (inclusive if reachable).
    ///   - factor: Multiplicative step between sizes (default: 10).
    /// - Returns: Array of input sizes in ascending order.
    public static func sizes(
        from: Cardinal,
        through: Cardinal
    ) -> [Int] {
        sizes(from: from, through: through, factor: 10)
    }

    /// Generates geometrically spaced input sizes with the given factor.
    ///
    /// - Parameters:
    ///   - from: Starting size (must be > 0).
    ///   - through: Maximum size (inclusive if reachable).
    ///   - factor: Multiplicative step between sizes (must be >= 2).
    /// - Returns: Array of input sizes in ascending order.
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
