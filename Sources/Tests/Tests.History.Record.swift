public import Cardinal
public import Sample
public import Time

extension Tests.History {
    /// A single benchmark run record.
    ///
    /// Each `.timed()` execution produces one record. Records are
    /// append-only to a JSONL file, building a temporal sequence
    /// for cross-run trend analysis.
    public struct Record: Sendable {
        /// Wall-clock instant when this measurement was taken.
        public let timestamp: Time::Time.Instant

        /// The test identifier.
        public let testID: Test.ID

        /// The metric that was evaluated.
        public let metric: Test.Benchmark.Metric

        /// The extracted metric value (convenience for trend analysis).
        public let value: Swift.Duration

        /// Full measurement with all individual durations.
        public let measurement: Test.Benchmark.Measurement

        /// Runtime and compile-time environment.
        public let environment: Test.Environment

        /// Coefficient of variation for this measurement.
        public let coefficientOfVariation: Double?

        /// Number of outliers (> 3 MAD from median).
        public let outliers: Cardinal?

        public init(
            timestamp: Time::Time.Instant,
            testID: Test.ID,
            metric: Test.Benchmark.Metric,
            value: Swift.Duration,
            measurement: Test.Benchmark.Measurement,
            environment: Test.Environment,
            coefficientOfVariation: Double?,
            outliers: Cardinal?
        ) {
            self.timestamp = timestamp
            self.testID = testID
            self.metric = metric
            self.value = value
            self.measurement = measurement
            self.environment = environment
            self.coefficientOfVariation = coefficientOfVariation
            self.outliers = outliers
        }
    }
}

extension Tests.History.Record {
    @available(*, deprecated, message: "the metric's value is value:, and outliers: is a Cardinal?")
    public init(
        timestamp: Time::Time.Instant,
        testID: Test.ID,
        metric: Test.Benchmark.Metric,
        metricValue: Swift.Duration,
        measurement: Test.Benchmark.Measurement,
        environment: Test.Environment,
        coefficientOfVariation: Double?,
        outlierCount: Int?
    ) {
        self.init(
            timestamp: timestamp,
            testID: testID,
            metric: metric,
            value: metricValue,
            measurement: measurement,
            environment: environment,
            coefficientOfVariation: coefficientOfVariation,
            outliers: outlierCount.map { Cardinal(UInt(clamping: $0)) }
        )
    }

    @available(*, deprecated, renamed: "value")
    public var metricValue: Swift.Duration { value }

    @available(*, deprecated, message: "outliers is a Cardinal?")
    public var outlierCount: Int? { outliers.map { Int(clamping: $0) } }
}
