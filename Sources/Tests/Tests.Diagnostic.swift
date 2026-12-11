public import Cardinal
public import Memory_Mapping
public import Sample
import Time

extension Tests {
    @frozen public struct Diagnostic: Sendable {
        public let name: Name

        public let metric: Test.Benchmark.Metric

        public let measurement: Test.Benchmark.Measurement

        public let environment: Test.Environment

        public let coefficientOfVariation: Double?

        public let medianAbsoluteDeviation: Swift.Duration?

        public let outliers: Cardinal?

        public let trend: Test.Benchmark.Trend

        public let threshold: Swift.Duration?

        public let exceedanceFactor: Double?

        public let allocations: [Memory.Allocation.Statistics]?

        public let baseline: Test.Benchmark.Measurement?

        public let comparison: Tests.Comparison?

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

    @available(*, deprecated, message: "outliers is a Cardinal?")
    public var outlierCount: Int? { outliers.map { Int(clamping: $0) } }
}
