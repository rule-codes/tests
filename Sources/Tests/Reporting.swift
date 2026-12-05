import Binary
public import Cardinal
import Console
import Formatter
import IEC_80000_13_Formatting
import Time

private let durationFormat = Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())

extension Tests {
    /// Print a performance measurement summary
    ///
    /// Example:
    /// ```swift
    /// let measurement = Tests.measure(iterations: 100) { operation() }
    /// Tests.report("Operation Name", measurement)
    /// ```
    public static func report(
        _ name: Swift.String,
        _ measurement: Test.Benchmark.Measurement,
        allocations: [Int]? = nil,
        peakMemory: Cardinal? = nil
    ) {
        var output = """
            ⏱️ \(name)
               Iterations: \(measurement.durations.count)
               Min:        \(measurement.min.formatted(durationFormat))
               Median:     \(measurement.median.formatted(durationFormat))
               Mean:       \(measurement.mean.formatted(durationFormat))
               p95:        \(measurement.p95.formatted(durationFormat))
               p99:        \(measurement.p99.formatted(durationFormat))
               Max:        \(measurement.max.formatted(durationFormat))
               StdDev:     \(measurement.deviation.standard.formatted(durationFormat))
            """

        if let allocations, !allocations.isEmpty {
            output += """

                   Allocations:
                     Min:      \((allocations.min() ?? 0).formatted(.bytes(.binary)))
                     Median:   \(allocations.sorted()[allocations.count / 2].formatted(.bytes(.binary)))
                     Max:      \((allocations.max() ?? 0).formatted(.bytes(.binary)))
                     Avg:      \((allocations.reduce(0, +) / allocations.count).formatted(.bytes(.binary)))
                """
        }

        if let peak = peakMemory.map({ Int(clamping: $0) }) {
            output += """

                   Peak Memory: \(peak.formatted(.bytes(.binary)))
                """
        }

        print(output)
    }

}

extension Tests {
    /// Console capability detection (cached).
    internal static let consoleCapability = Console.Capability.detect()

    /// Center text within a given width.
    internal static func center(_ text: Swift.String, width: Int) -> Swift.String {
        let padding = width - text.count
        guard padding > 0 else { return text }

        return Swift.String(repeating: " ", count: padding / 2) + text
            + Swift.String(repeating: " ", count: padding - padding / 2)
    }
}

extension Tests {
    /// Print comparison report for multiple benchmarks
    public static func report(comparisons: [Tests.Comparison]) {
        let boxWidth = 58
        let title = "PERFORMANCE COMPARISON REPORT"
        let centeredTitle = center(title, width: boxWidth)

        print("\n╔══════════════════════════════════════════════════════════╗")
        print("║\(centeredTitle)║")
        print("╚══════════════════════════════════════════════════════════╝\n")

        for comparison in comparisons {
            print(comparison.formatted())
            print("")
        }

        let regressions = comparisons.filter { $0.isRegression }.count
        let improvements = comparisons.filter { $0.isImprovement }.count
        let neutral = comparisons.count - regressions - improvements

        let summaryText =
            "Summary: \(improvements) improvements, \(neutral) neutral, \(regressions) regressions"
        let summaryColored = Console.Style.bold.apply(
            to: summaryText,
            capability: consoleCapability
        )
        print(summaryColored)
        print("╚══════════════════════════════════════════════════════════╝\n")
    }
}

extension Tests {
    @available(*, deprecated, message: "peakMemory: is a Cardinal")
    @_disfavoredOverload
    public static func report<Peak: BinaryInteger>(
        _ name: Swift.String,
        _ measurement: Test.Benchmark.Measurement,
        allocations: [Int]? = nil,
        peakMemory: Peak?
    ) {
        report(
            name,
            measurement,
            allocations: allocations,
            peakMemory: peakMemory.map { Cardinal(UInt(clamping: $0)) }
        )
    }
}
