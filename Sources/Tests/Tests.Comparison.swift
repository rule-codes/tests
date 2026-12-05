import Console
import Formatter
public import Sample
public import Time

extension Tests {
    /// Performance comparison report between current and baseline measurements.
    public struct Comparison: Sendable {
        public let name: Swift.String
        public let current: Test.Benchmark.Measurement
        public let baseline: Test.Benchmark.Measurement
        public let metric: Test.Benchmark.Metric

        public init(
            name: Swift.String,
            current: Test.Benchmark.Measurement,
            baseline: Test.Benchmark.Measurement,
            metric: Test.Benchmark.Metric = .median
        ) {
            self.name = name
            self.current = current
            self.baseline = baseline
            self.metric = metric
        }
    }
}

extension Tests.Comparison {
    /// The metric's value of the current and of the baseline measurement.
    public var values: (current: Swift.Duration, baseline: Swift.Duration) {
        (metric.extract(from: current), metric.extract(from: baseline))
    }

    public var change: Double {
        let comparison = Sample.Comparison(
            baseline: baseline.batch,
            current: current.batch,
            metric: metric,
            polarity: .lowerIsBetter
        )
        return comparison.change(using: .duration) ?? 0.0
    }

    public var isRegression: Bool { change > 0 }
    public var isImprovement: Bool { change < 0 }

    public func formatted() -> Swift.String {
        let changeSymbol = isRegression ? "↑" : "↓"
        let changeEmoji = isRegression ? "🔴" : "🟢"

        let nameColored = (isRegression ? Console.Style.error : .success)
            .apply(to: name, capability: Tests.consoleCapability)

        let changeText =
            "\(changeSymbol) \(abs(change).formatted(Formatter::Formatter.Number(fractionDigits: 1, scale: .percent)))"
        let changeColored = (isRegression ? Console.Style.error : .success)
            .apply(to: changeText, capability: Tests.consoleCapability)

        return """
            \(changeEmoji) \(nameColored)
                Baseline: \(values.baseline.formatted(Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())))
                Current:  \(values.current.formatted(Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())))
                Change:   \(changeColored)
            """
    }
}

extension Tests.Comparison {
    @available(*, deprecated, renamed: "values.current")
    public var currentValue: Swift.Duration { values.current }

    @available(*, deprecated, renamed: "values.baseline")
    public var baselineValue: Swift.Duration { values.baseline }
}
