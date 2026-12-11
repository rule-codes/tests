public import Cardinal
public import Sample
public import Time

extension Tests.History {
    @frozen public struct Record: Sendable {
        public let timestamp: Time::Time.Instant

        public let testID: Test.ID

        public let metric: Test.Benchmark.Metric

        public let value: Swift.Duration

        public let measurement: Test.Benchmark.Measurement

        public let environment: Test.Environment

        public let coefficientOfVariation: Double?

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

    @available(*, deprecated, message: "outliers is a Cardinal?")
    public var outlierCount: Int? { outliers.map { Int(clamping: $0) } }
}
