public import Cardinal
public import Memory_Mapping
public import Sample
public import Time

extension Tests {
    /// Structured performance diagnostic aggregating all enrichment data.
    ///
    /// Built by the `.timed` scope provider after measurement. Contains
    /// everything an AI agent or developer needs to diagnose a performance
    /// regression without further computation.
    public struct Diagnostic: Sendable {
        /// The names of the test: its own, its suite's, and the qualified one.
        public let name: Name

        /// The metric that was checked (median, p95, etc.).
        public let metric: Test.Benchmark.Metric

        /// Full measurement with all individual durations and batch statistics.
        public let measurement: Test.Benchmark.Measurement

        /// Runtime and compile-time environment.
        public let environment: Test.Environment

        /// Coefficient of variation (percentage). nil if < 2 iterations.
        public let coefficientOfVariation: Double?

        /// Median Absolute Deviation. nil if empty.
        public let medianAbsoluteDeviation: Swift.Duration?

        /// Number of outliers (> 3 MAD from median). nil if empty.
        public let outliers: Cardinal?

        /// Temporal trend analysis result.
        public let trend: Test.Benchmark.Trend

        /// Configured threshold, or nil if no threshold was set.
        public let threshold: Swift.Duration?

        /// How much the actual value exceeds the threshold (actual / threshold).
        /// nil if no threshold was configured or threshold was not exceeded.
        public let exceedanceFactor: Double?

        /// Allocation statistics per iteration. nil if allocation tracking was not enabled.
        public let allocations: [Memory.Allocation.Statistics]?

        /// Stored baseline measurement, if loaded.
        public let baseline: Test.Benchmark.Measurement?

        /// Comparison result between current and baseline.
        public let comparison: Tests.Comparison?

        /// Cross-run trend analysis from historical records.
        public let historyAnalysis: Tests.History.Analysis?

        public init(
            name: Name,
            metric: Test.Benchmark.Metric,
            measurement: Test.Benchmark.Measurement,
            environment: Test.Environment,
            coefficientOfVariation: Double?,
            medianAbsoluteDeviation: Swift.Duration?,
            outliers: Cardinal?,
            trend: Test.Benchmark.Trend,
            threshold: Swift.Duration?,
            exceedanceFactor: Double?,
            allocations: [Memory.Allocation.Statistics]?,
            baseline: Test.Benchmark.Measurement? = nil,
            comparison: Tests.Comparison? = nil,
            historyAnalysis: Tests.History.Analysis? = nil
        ) {
            self.name = name
            self.metric = metric
            self.measurement = measurement
            self.environment = environment
            self.coefficientOfVariation = coefficientOfVariation
            self.medianAbsoluteDeviation = medianAbsoluteDeviation
            self.outliers = outliers
            self.trend = trend
            self.threshold = threshold
            self.exceedanceFactor = exceedanceFactor
            self.allocations = allocations
            self.baseline = baseline
            self.comparison = comparison
            self.historyAnalysis = historyAnalysis
        }
    }
}

extension Tests.Diagnostic {
    @available(*, deprecated, message: "the names are name: .init(test:suite:qualified:), and outliers: is a Cardinal?")
    public init(
        testName: Swift.String,
        suiteName: Swift.String? = nil,
        qualifiedName: Swift.String,
        metric: Test.Benchmark.Metric,
        measurement: Test.Benchmark.Measurement,
        environment: Test.Environment,
        coefficientOfVariation: Double?,
        medianAbsoluteDeviation: Swift.Duration?,
        outlierCount: Int?,
        trend: Test.Benchmark.Trend,
        threshold: Swift.Duration?,
        exceedanceFactor: Double?,
        allocations: [Memory.Allocation.Statistics]?,
        baseline: Test.Benchmark.Measurement? = nil,
        comparison: Tests.Comparison? = nil,
        historyAnalysis: Tests.History.Analysis? = nil
    ) {
        self.init(
            name: .init(test: testName, suite: suiteName, qualified: qualifiedName),
            metric: metric,
            measurement: measurement,
            environment: environment,
            coefficientOfVariation: coefficientOfVariation,
            medianAbsoluteDeviation: medianAbsoluteDeviation,
            outliers: outlierCount.map { Cardinal(UInt(clamping: $0)) },
            trend: trend,
            threshold: threshold,
            exceedanceFactor: exceedanceFactor,
            allocations: allocations,
            baseline: baseline,
            comparison: comparison,
            historyAnalysis: historyAnalysis
        )
    }

    @available(*, deprecated, renamed: "name.test")
    public var testName: Swift.String { name.test }

    @available(*, deprecated, renamed: "name.suite")
    public var suiteName: Swift.String? { name.suite }

    @available(*, deprecated, renamed: "name.qualified")
    public var qualifiedName: Swift.String { name.qualified }

    @available(*, deprecated, message: "outliers is a Cardinal?")
    public var outlierCount: Int? { outliers.map { Int(clamping: $0) } }
}
