public import Cardinal
import Time

extension Tests.History {
    @frozen public struct Analysis: Sendable {
        public let trend: Test.Benchmark.Trend

        public let records: Cardinal

        public let latest: Swift.Duration

        public let earliest: Swift.Duration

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
    public static func analyze(_ records: [Tests.History.Record]) -> Self? {
        guard records.count >= 3 else { return nil }

        let sorted = records.sorted { $0.timestamp < $1.timestamp }
        let values = sorted.map { $0.value }
        let trend = Test.Benchmark.Trend(mannKendall: values)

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

    @available(*, deprecated, message: "records is a Cardinal")
    public var recordCount: Int { Int(clamping: records) }
}
