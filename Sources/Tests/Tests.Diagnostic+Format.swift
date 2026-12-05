import Cardinal
import Console
import Formatter
import Tagged

private let durationFormat = Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())

extension Tests.Diagnostic {

    /// Human-readable formatted diagnostic for console output.
    public func formatted() -> Swift.String {
        let m = measurement
        let cap = Tests.consoleCapability

        var lines: [Swift.String] = []

        if let factor = exceedanceFactor {
            let header = Console.Style.error.apply(
                to: "PERFORMANCE THRESHOLD EXCEEDED",
                capability: cap
            )
            lines.append(header)
            lines.append("  Test:     \(name.qualified)")
            lines.append("  Metric:   \(metric)")
            guard let threshold else {
                preconditionFailure("an exceedance factor implies a configured threshold")
            }
            lines.append("  Expected: < \(threshold.formatted(durationFormat))")
            lines.append("  Actual:   \(metric.extract(from: m).formatted(durationFormat))")
            let factorStr =
                "\(factor.formatted(Formatter::Formatter.Number(fractionDigits: 2)))x threshold"
            lines.append("  Factor:   \(Console.Style.error.apply(to: factorStr, capability: cap))")
        } else {
            let header = Console.Style.success.apply(
                to: "PERFORMANCE MEASUREMENT",
                capability: cap
            )
            lines.append(header)
            lines.append("  Test:     \(name.qualified)")
            lines.append("  Metric:   \(metric)")
            lines.append("  Value:    \(metric.extract(from: m).formatted(durationFormat))")
        }

        lines.append("")
        lines.append("  Distribution:")
        lines.append(
            "    Median: \(m.median.formatted(durationFormat))  Mean: \(m.mean.formatted(durationFormat))  StdDev: \(m.deviation.standard.formatted(durationFormat))"
        )

        if let cv = coefficientOfVariation {
            let cvStr = "\(cv.formatted(Formatter::Formatter.Number(fractionDigits: 2)))%"
            let label: Swift.String =
                if cv <= 5.0 {
                    Console.Style.success.apply(
                        to: "STABLE - result is trustworthy",
                        capability: cap
                    )
                } else if cv <= 10.0 {
                    Console.Style.warning.apply(
                        to: "MODERATE - consider more iterations",
                        capability: cap
                    )
                } else {
                    Console.Style.error.apply(
                        to: "NOISY - result may be unreliable",
                        capability: cap
                    )
                }
            lines.append("    CV:     \(cvStr) (\(label))")
        }

        lines.append(
            "    Min:    \(m.min.formatted(durationFormat))  Max: \(m.max.formatted(durationFormat))"
        )
        lines.append(
            "    p95:    \(m.p95.formatted(durationFormat))  p99: \(m.p99.formatted(durationFormat))"
        )

        if let mad = medianAbsoluteDeviation {
            let outlierStr = outliers.map { "\($0) of \(m.durations.count)" } ?? "?"
            lines.append("    MAD:    \(mad.formatted(durationFormat))   Outliers: \(outlierStr)")
        }

        lines.append("")
        lines.append("  Trend:")
        let zStr = trend.z.formatted(Formatter::Formatter.Number(fractionDigits: 2))
        let trendLabel: Swift.String =
            if trend.interpretation == .increasing {
                Console.Style.error.apply(
                    to: "INCREASING - possible thermal throttle",
                    capability: cap
                )
            } else if trend.interpretation == .decreasing {
                Console.Style.warning.apply(
                    to: "DECREASING - possible caching/warmup effect",
                    capability: cap
                )
            } else {
                "NO TREND - not thermal throttle"
            }
        lines.append("    Mann-Kendall Z: \(zStr) (\(trendLabel))")

        if let comparison {
            lines.append("")
            lines.append("  Baseline Comparison:")
            lines.append("    Baseline: \(comparison.values.baseline.formatted(durationFormat))")
            lines.append("    Current:  \(comparison.values.current.formatted(durationFormat))")
            let changePercent = (comparison.change * 100.0).formatted(
                Formatter::Formatter.Number(fractionDigits: 2)
            )
            if comparison.isRegression {
                let label = Console.Style.error.apply(
                    to: "REGRESSION +\(changePercent)%",
                    capability: cap
                )
                lines.append("    Change:   \(label)")
            } else if comparison.isImprovement {
                let label = Console.Style.success.apply(
                    to: "IMPROVEMENT \(changePercent)%",
                    capability: cap
                )
                lines.append("    Change:   \(label)")
            } else {
                lines.append("    Change:   NO CHANGE")
            }
        } else if baseline == nil, comparison == nil {
        }

        if let history = historyAnalysis {
            lines.append("")
            lines.append("  History (\(history.records) runs):")
            let historyZStr = history.trend.z.formatted(
                Formatter::Formatter.Number(fractionDigits: 2)
            )
            let historyTrendLabel: Swift.String =
                if history.trend.interpretation == .increasing {
                    Console.Style.error.apply(
                        to: "DEGRADING over time",
                        capability: cap
                    )
                } else if history.trend.interpretation == .decreasing {
                    Console.Style.success.apply(
                        to: "IMPROVING over time",
                        capability: cap
                    )
                } else {
                    "STABLE across runs"
                }
            lines.append("    Cross-run Z:  \(historyZStr) (\(historyTrendLabel))")
            lines.append("    Earliest:     \(history.earliest.formatted(durationFormat))")
            lines.append("    Latest:       \(history.latest.formatted(durationFormat))")
            let changePercent = (history.overallChange * 100.0).formatted(
                Formatter::Formatter.Number(fractionDigits: 2)
            )
            lines.append("    Overall:      \(changePercent)%")
        }

        lines.append("")
        lines.append("  Environment:")
        lines.append("    Architecture:  \(environment.architecture)")
        lines.append(
            "    CPU Cores:     \(environment.processors.physical) (physical) / \(environment.processors.logical) (logical)"
        )
        let memGB = Double(environment.memoryBytes.rawValue) / (1024.0 * 1024.0 * 1024.0)
        lines.append("    Memory:        \(Int(memGB.rounded())) GB")
        lines.append("    Swift:         \(environment.version.swift)")
        lines.append("    Optimization:  \(environment.optimization.rawValue)")

        var flagParts: [Swift.String] = []
        if environment.features.nonisolatedNonsendingByDefault {
            flagParts.append("NonisolatedNonsendingByDefault=true")
        }
        if environment.features.strictMemorySafety {
            flagParts.append("StrictMemorySafety=true")
        }
        if flagParts.isEmpty {
            flagParts.append("none")
        }
        lines.append("    Feature Flags: \(flagParts.joined(separator: ", "))")
        lines.append("    OS:            \(environment.version.system)")

        return lines.joined(separator: "\n")
    }

    /// Structured JSON block delimited for AI agent parsing.
    ///
    /// Emits JSON between `<!-- PERFORMANCE_DIAGNOSTIC_BEGIN -->` and
    /// `<!-- PERFORMANCE_DIAGNOSTIC_END -->` markers. AI agents can extract
    /// this block via simple string search without regex.
    public func json() -> Swift.String {
        let m = measurement
        let metricValue = metric.extract(from: m)

        var json: [Swift.String] = []
        json.append("<!-- PERFORMANCE_DIAGNOSTIC_BEGIN -->")
        json.append("{")
        json.append("  \"test\": \(_jsonString(name.test)),")
        if let suite = name.suite {
            json.append("  \"suite\": \(_jsonString(suite)),")
        }
        json.append("  \"qualified_name\": \(_jsonString(name.qualified)),")
        json.append(
            "  \"status\": \(exceedanceFactor != nil ? "\"THRESHOLD_EXCEEDED\"" : "\"PASS\""),"
        )
        json.append("  \"metric\": \(_jsonString("\(metric)")),")

        if let t = threshold {
            json.append("  \"threshold\": \(t.in.seconds),")
        }
        json.append("  \"actual\": \(metricValue.in.seconds),")

        if let factor = exceedanceFactor {
            json.append(
                "  \"factor\": \(factor.formatted(Formatter::Formatter.Number(fractionDigits: 2))),"
            )
        }

        json.append("  \"distribution\": {")
        json.append("    \"count\": \(m.durations.count),")
        json.append("    \"min\": \(m.min.in.seconds),")
        json.append("    \"median\": \(m.median.in.seconds),")
        json.append("    \"mean\": \(m.mean.in.seconds),")
        json.append("    \"max\": \(m.max.in.seconds),")
        json.append("    \"stddev\": \(m.deviation.standard.in.seconds),")
        if let cv = coefficientOfVariation {
            json.append(
                "    \"cv\": \(cv.formatted(Formatter::Formatter.Number(fractionDigits: 2))),"
            )
        }
        if let mad = medianAbsoluteDeviation {
            json.append("    \"mad\": \(mad.in.seconds),")
        }
        json.append("    \"p95\": \(m.p95.in.seconds),")
        json.append("    \"p99\": \(m.p99.in.seconds),")
        if let outliers {
            json.append("    \"outliers\": \(outliers)")
        } else {
            json.append("    \"outliers\": null")
        }
        json.append("  },")

        json.append("  \"trend\": {")
        json.append(
            "    \"mann_kendall_z\": \(trend.z.formatted(Formatter::Formatter.Number(fractionDigits: 2))),"
        )
        json.append("    \"interpretation\": \(_jsonString(trend.interpretation.rawValue))")
        json.append("  },")

        json.append("  \"environment\": {")
        json.append("    \"arch\": \(_jsonString(environment.architecture)),")
        json.append("    \"physical_cores\": \(environment.processors.physical),")
        json.append("    \"logical_cores\": \(environment.processors.logical),")
        json.append("    \"memory_bytes\": \(environment.memoryBytes),")
        json.append("    \"swift_version\": \(_jsonString(environment.version.swift)),")
        json.append("    \"optimization\": \(_jsonString(environment.optimization.rawValue)),")
        json.append("    \"feature_flags\": {")
        json.append(
            "      \"NonisolatedNonsendingByDefault\": \(environment.features.nonisolatedNonsendingByDefault),"
        )
        json.append("      \"StrictMemorySafety\": \(environment.features.strictMemorySafety)")
        json.append("    },")
        json.append("    \"os\": \(_jsonString(environment.version.system))")
        json.append("  },")

        if let comparison {
            json.append("  \"baseline\": {")
            json.append("    \"value\": \(comparison.values.baseline.in.seconds),")
            json.append(
                "    \"change\": \(comparison.change.formatted(Formatter::Formatter.Number(fractionDigits: 4))),"
            )
            json.append("    \"is_regression\": \(comparison.isRegression)")
            json.append("  },")
        }

        if let history = historyAnalysis {
            json.append("  \"history\": {")
            json.append("    \"record_count\": \(history.records),")
            json.append(
                "    \"mann_kendall_z\": \(history.trend.z.formatted(Formatter::Formatter.Number(fractionDigits: 2))),"
            )
            json.append(
                "    \"interpretation\": \(_jsonString(history.trend.interpretation.rawValue)),"
            )
            json.append("    \"earliest_s\": \(history.earliest.in.seconds),")
            json.append("    \"latest_s\": \(history.latest.in.seconds),")
            json.append(
                "    \"overall_change\": \(history.overallChange.formatted(Formatter::Formatter.Number(fractionDigits: 4)))"
            )
            json.append("  },")
        }

        let durationsStr = m.durations.map {
            "\($0.in.seconds.formatted(Formatter::Formatter.Number(fractionDigits: 6)))"
        }
        .joined(separator: ", ")
        json.append("  \"durations_seconds\": [\(durationsStr)]")

        json.append("}")
        json.append("<!-- PERFORMANCE_DIAGNOSTIC_END -->")

        return json.joined(separator: "\n")
    }

    /// Simple JSON string escaping without Foundation.
    private func _jsonString(_ s: Swift.String) -> Swift.String {
        var result = "\""
        for c in s {
            switch c {
            case "\\": result += "\\\\"
            case "\"": result += "\\\""
            case "\n": result += "\\n"
            case "\r": result += "\\r"
            case "\t": result += "\\t"
            default: result.append(c)
            }
        }
        result += "\""
        return result
    }
}

extension Tests.Diagnostic {
    @available(*, deprecated, renamed: "json()")
    public func jsonBlock() -> Swift.String { json() }
}
