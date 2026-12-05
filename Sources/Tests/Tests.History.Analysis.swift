public import Cardinal
public import Time

extension Tests.History {
    /// Cross-run trend analysis computed from historical records.
    ///
    /// Uses Mann-Kendall on the temporal sequence of metric values
    /// to detect performance regressions that develop gradually
    /// over multiple runs — the kind that within-run analysis misses.
    public struct Analysis: Sendable {
        /// Temporal trend across all historical runs.
        ///
        /// An `.increasing` trend on timing data means degradation.
        public let trend: Test.Benchmark.Trend

        /// Number of historical records analyzed.
        public let records: Cardinal

        /// The metric value from the most recent record.
        public let latest: Swift.Duration

        /// The metric value from the earliest record.
        public let earliest: Swift.Duration

        /// Overall change from earliest to latest as a fraction.
        ///
        /// Positive means degradation (duration increased).
        /// Example: `0.15` means 15% slower than the earliest record.
        public let overallChange: Double

        public init(
            trend: Test.Benchmark.Trend,
            records: Cardinal,
            latest: Swift.Duration,
            earliest: Swift.Duration,
            overallChange: Double
        ) {
            self.trend = trend
            self.records = records
            self.latest = latest
            self.earliest = earliest
            self.overallChange = overallChange
        }
    }
}

extension Tests.History.Analysis {
    /// Analyzes a sequence of historical records for temporal trend.
    ///
    /// Requires at least 3 records for meaningful trend detection.
    /// Records are sorted by timestamp before analysis.
    ///
    /// - Parameter records: Historical run records.
    /// - Returns: Analysis result, or `nil` if fewer than 3 records.
    public static func analyze(_ records: [Tests.History.Record]) -> Self? {
        guard records.count >= 3 else { return nil }

        let sorted = records.sorted { $0.timestamp < $1.timestamp }
        let values = sorted.map { $0.value }
        let trend = Test.Benchmark.Trend.mannKendall(values)

        guard let earliest = sorted.first?.value, let latest = sorted.last?.value else {
            return nil
        }

        let overallChange: Double
        if earliest > .zero {
            overallChange = (latest.in.seconds - earliest.in.seconds) / earliest.in.seconds
        } else {
            overallChange = 0.0
        }

        return Self(
            trend: trend,
            records: Cardinal(UInt(records.count)),
            latest: latest,
            earliest: earliest,
            overallChange: overallChange
        )
    }
}

extension Tests.History.Analysis {
    @available(*, deprecated, message: "rewrite: init(trend: $0, records: Cardinal(UInt(clamping: $1)), latest: $2, earliest: $3, overallChange: $4)")
    public init(
        trend: Test.Benchmark.Trend,
        recordCount: Int,
        latestValue: Swift.Duration,
        earliestValue: Swift.Duration,
        overallChange: Double
    ) {
        self.init(
            trend: trend,
            records: Cardinal(UInt(clamping: recordCount)),
            latest: latestValue,
            earliest: earliestValue,
            overallChange: overallChange
        )
    }

    @available(*, deprecated, message: "records is a Cardinal")
    public var recordCount: Int { Int(clamping: records) }

    @available(*, deprecated, renamed: "latest")
    public var latestValue: Swift.Duration { latest }

    @available(*, deprecated, renamed: "earliest")
    public var earliestValue: Swift.Duration { earliest }
}
