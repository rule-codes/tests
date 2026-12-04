import Dependency
import File_System
import IO_Kernel
import Kernel
import Kernel_Clock
import Memory_Mapping
import Thread_Pool
public import Witness

extension Test.Trait.Scope {
    /// A scope provider that wraps test execution with trait-specific behavior.
    ///
    /// Scope providers replace the hardcoded execution chain in the runner.
    /// Each provider checks whether it should activate for a given trait collection,
    /// and if so, wraps the test execution with its behavior.
    public struct Provider: Sendable, Witness.`Protocol` {
        /// Unique identifier for this provider.
        public let id: Swift.String

        /// Execution priority (lower runs first, wrapping outer).
        // swift-linter:disable:next int public parameter
        // REASON: a sort key that any integer may be, as 50 and 300 are; it is no count and no position, and providers order by it.
        public let priority: Int

        /// Determines whether this provider should activate for the given traits.
        public var shouldActivate: @Sendable (Test.Trait.Collection) -> Bool

        /// Wraps the test execution with this provider's behavior.
        public var provide:
            @Sendable (
                Test.Plan.Entry,
                Test.Trait.Collection,
                @Sendable () async throws(Error) -> Void
            ) async throws(Error) -> Void

        /// Creates a scope provider.
        ///
        /// - Parameters:
        ///   - id: Unique identifier.
        ///   - priority: Execution priority (lower runs first).
        ///   - shouldActivate: Predicate for activation.
        ///   - provide: The scoping closure.
        public init(
            id: Swift.String,
            // swift-linter:disable:next int public parameter
            // REASON: a sort key that any integer may be, as 50 and 300 are; it is no count and no position, and providers order by it.
            priority: Int,
            shouldActivate: @escaping @Sendable (Test.Trait.Collection) -> Bool,
            provide:
                @escaping @Sendable (
                    Test.Plan.Entry,
                    Test.Trait.Collection,
                    @Sendable () async throws(Error) -> Void
                ) async throws(Error) -> Void
        ) {
            self.id = id
            self.priority = priority
            self.shouldActivate = shouldActivate
            self.provide = provide
        }
    }
}

extension Test.Trait.Scope.Provider {
    /// Scope provider that injects snapshot configuration into the dependency scope.
    public static var snapshot: Self {
        Self(
            id: "snapshot",
            priority: 300,
            shouldActivate: { $0[Test.Trait.Snapshot.self] != nil },
            provide: _snapshotScope
        )
    }

    @Sendable
    private static func _snapshotScope(
        _ entry: Test.Plan.Entry,
        _ traits: Test.Trait.Collection,
        _ operation: @Sendable () async throws(Error) -> Void
    ) async throws(Error) {
        guard let snapshot = traits[Test.Trait.Snapshot.self] else {
            preconditionFailure("the snapshot scope runs only for entries carrying the trait")
        }
        try await Dependency.Scope.with(
            { $0[Test.Snapshot.Configuration.Key.self] = snapshot.configuration },
            operation: operation
        )
    }
}

extension Test.Trait.Scope.Provider {
    /// Scope provider for timed benchmark measurement.
    public static var timed: Self {
        Self(
            id: "timed",
            priority: 50,
            shouldActivate: { $0[Test.Trait.Timed.self] != nil },
            provide: _timedScope
        )
    }

    @Sendable
    private static func _timedScope(
        _ entry: Test.Plan.Entry,
        _ traits: Test.Trait.Collection,
        _ operation: @Sendable () async throws(Error) -> Void
    ) async throws(Error) {
        guard let config = traits[Test.Trait.Timed.self] else {
            preconditionFailure("the timed scope runs only for entries carrying the trait")
        }

        for _ in 0..<config.iteration.warmup {
            try await operation()
        }

        var durations: [Duration] = []
        durations.reserveCapacity(config.iteration.count)
        var allocationStats: [Memory.Allocation.Statistics]? =
            config.evaluation.trackAllocations ? [] : nil

        for _ in 0..<config.iteration.count {
            let before =
                config.evaluation.trackAllocations
                ? Memory.Allocation.Statistics.capture()
                : nil
            let start = Clock::Clock.Continuous.now
            try await operation()
            durations.append(Clock::Clock.Continuous.now.offset - start.offset)
            if let before {
                let after = Memory.Allocation.Statistics.capture()
                allocationStats?.append(Memory.Allocation.Statistics.delta(from: before, to: after))
            }
        }

        let measurement = Test.Benchmark.Measurement(durations: durations)

        let environment = Test.Environment.capture()

        let root = Tests.Baseline.Storage.root()

        var storedBaseline: Test.Benchmark.Measurement? = nil
        var comparison: Tests.Comparison? = nil

        if config.evaluation.baselineTolerance != nil {
            let baselinePath = Tests.Baseline.Storage.path(
                root: root,
                testID: entry.id,
                fingerprint: environment.fingerprint
            )
            let recording = Tests.Baseline.Recording.current

            do throws(Kernel.Thread.Pool.Error) {
                storedBaseline = try await Tests.Baseline.Storage.load(at: baselinePath)
            } catch {}

            if let baseline = storedBaseline {
                comparison = Tests.Comparison(
                    name: entry.id.name,
                    current: measurement,
                    baseline: baseline,
                    metric: config.evaluation.metric
                )

                if recording == .all {
                    do throws(Either<Kernel.Thread.Pool.Error, Tests.Baseline.Storage.Error>) {
                        try await Tests.Baseline.Storage.save(measurement, to: baselinePath)
                    } catch {
                    }
                }
            } else {
                switch recording {
                case .normal, .all:
                    do throws(Either<Kernel.Thread.Pool.Error, Tests.Baseline.Storage.Error>) {
                        try await Tests.Baseline.Storage.save(measurement, to: baselinePath)
                    } catch {
                    }

                case .never:
                    throw .baselineMissing(
                        test: entry.id.name,
                        path: Swift.String(baselinePath)
                    )
                }
            }
        }

        let cv = measurement.coefficientOfVariation
        let mad = measurement.medianAbsoluteDeviation
        let outliers = measurement.outlierCount().map { Cardinal(UInt(clamping: $0)) }
        let trend = Test.Benchmark.Trend.mannKendall(measurement.durations)

        let metricValue = config.evaluation.metric.extract(from: measurement)
        let exceeded = config.evaluation.threshold.map { metricValue > $0 } ?? false
        let factor: Double? =
            if let threshold = config.evaluation.threshold, exceeded {
                metricValue.inSeconds / threshold.inSeconds
            } else {
                nil
            }

        var historyAnalysis: Tests.History.Analysis? = nil

        if Tests.History.Storage.isEnabled {
            let record = Tests.History.Record(
                timestamp: Kernel.Time.realtime(),
                testID: entry.id,
                metric: config.evaluation.metric,
                value: metricValue,
                measurement: measurement,
                environment: environment,
                coefficientOfVariation: cv,
                outliers: outliers
            )

            do throws(Either<Kernel.Thread.Pool.Error, Tests.History.Storage.Error>) {
                try await Tests.History.Storage.append(record, root: root)
            } catch {
            }

            let records: [Tests.History.Record]
            do throws(Kernel.Thread.Pool.Error) {
                records = try await Tests.History.Storage.load(
                    root: root,
                    testID: entry.id,
                    fingerprint: environment.fingerprint
                )
            } catch {
                records = []
            }
            historyAnalysis = Tests.History.Analysis.analyze(records)
        }

        let diagnostic = Tests.Diagnostic(
            name: .init(
                test: entry.id.name,
                suite: entry.id.suite,
                qualified: entry.id.fullyQualifiedName
            ),
            metric: config.evaluation.metric,
            measurement: measurement,
            environment: environment,
            coefficientOfVariation: cv,
            medianAbsoluteDeviation: mad,
            outliers: outliers,
            trend: trend,
            threshold: config.evaluation.threshold,
            exceedanceFactor: factor,
            allocations: allocationStats,
            baseline: storedBaseline,
            comparison: comparison,
            historyAnalysis: historyAnalysis
        )

        Tests.Diagnostic.Collector.shared.append(diagnostic)

        if exceeded, let threshold = config.evaluation.threshold {
            throw .benchmarkFailed(
                .thresholdExceeded(
                    test: entry.id.name,
                    metric: config.evaluation.metric,
                    expected: threshold,
                    actual: metricValue
                )
            )
        }

        if let comparison, let tolerance = config.evaluation.baselineTolerance,
            comparison.change > tolerance
        {
            throw .benchmarkFailed(
                .regressionDetected(
                    test: entry.id.name,
                    metric: config.evaluation.metric,
                    baseline: comparison.values.baseline,
                    current: comparison.values.current,
                    regression: comparison.change,
                    tolerance: tolerance
                )
            )
        }
    }
}

extension Test.Trait.Scope.Provider {
    @available(*, deprecated, renamed: "init(id:priority:shouldActivate:provide:)")
    public init(
        id: Swift.String,
        // swift-linter:disable:next int public parameter
        // REASON: a sort key that any integer may be, as 50 and 300 are; it is no count and no position, and providers order by it.
        priority: Int,
        shouldActivate: @escaping @Sendable (Test.Trait.Collection) -> Bool,
        provideScope:
            @escaping @Sendable (
                Test.Plan.Entry,
                Test.Trait.Collection,
                @Sendable () async throws(Error) -> Void
            ) async throws(Error) -> Void
    ) {
        self.init(id: id, priority: priority, shouldActivate: shouldActivate, provide: provideScope)
    }

    @available(*, deprecated, renamed: "provide")
    public var provideScope:
        @Sendable (
            Test.Plan.Entry,
            Test.Trait.Collection,
            @Sendable () async throws(Error) -> Void
        ) async throws(Error) -> Void
    {
        get { provide }
        set { provide = newValue }
    }
}
