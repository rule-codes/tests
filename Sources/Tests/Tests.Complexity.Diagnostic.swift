import Console
import Formatter
import Test

extension Tests.Complexity {
    /// Structured complexity diagnostic aggregating classification results.
    ///
    /// Built by ``analyze(sizes:warmup:iterations:metric:policy:operation:)``
    /// and returned directly. Contains the ``Result`` plus everything needed
    /// to diagnose a complexity regression or understand a classification.
    ///
    /// Access the interpreted result via ``result``:
    /// ```swift
    /// let diagnostic = try Tests.Complexity.analyze(sizes: [...]) { n in ... }
    /// #expect(diagnostic.result.isNoWorseThan(.linearithmic))
    /// ```
    public struct Diagnostic: Sendable {
        /// The classification result.
        public let result: Tests.Complexity.Result

        /// Per-size-point measurements as (size, duration) pairs.
        public let points: [(size: Int, metric: Swift.Duration)]

        /// The metric used for extraction.
        public let metric: Sample.Metric

        /// The policy applied.
        public let policy: Policy

        /// Baseline comparison, populated when a baseline key is provided.
        public var baselineComparison: Baseline.Comparison?

        public init(
            result: Tests.Complexity.Result,
            points: [(size: Int, metric: Swift.Duration)],
            metric: Sample.Metric,
            policy: Policy,
            baselineComparison: Baseline.Comparison? = nil
        ) {
            self.result = result
            self.points = points
            self.metric = metric
            self.policy = policy
            self.baselineComparison = baselineComparison
        }
    }
}

extension Tests.Complexity.Diagnostic {

    /// Human-readable formatted diagnostic for console output.
    public func formatted() -> Swift.String {
        let cap = Tests.consoleCapability
        let evidence = result.evidence
        var lines: [Swift.String] = []

        let header: Swift.String =
            if result.confidence == .inconclusive {
                Console.Style.warning.apply(
                    to: "COMPLEXITY ANALYSIS — INCONCLUSIVE",
                    capability: cap
                )
            } else if let best = result.best {
                Console.Style.success.apply(
                    // swift-linter:disable:next chained rawvalue access
                    // REASON: the raw value of test's enum `Test.Benchmark.Complexity.Class` is its spelling, not a wrapper's storage.
                    to: "COMPLEXITY ANALYSIS — \(best.complexity.rawValue.uppercased())",
                    capability: cap
                )
            } else {
                Console.Style.warning.apply(
                    to: "COMPLEXITY ANALYSIS — NO RESULT",
                    capability: cap
                )
            }
        lines.append(header)

        lines.append("")
        lines.append("  Continuous Exponent:")
        let k = evidence.exponent.value.formatted(Formatter::Formatter.Number(fractionDigits: 3))
        let r2 = evidence.exponent.fit.rSquared.formatted(
            Formatter::Formatter.Number(fractionDigits: 4)
        )
        lines.append("    k = \(k)  (T ≈ c·nᵏ)")
        lines.append("    R² = \(r2)")

        if let best = result.best {
            lines.append("")
            lines.append("  Best Candidate:")
            let bestR2 = best.regression.rSquared.formatted(
                Formatter::Formatter.Number(fractionDigits: 4)
            )
            lines.append("    \(best.complexity.rawValue)  R² = \(bestR2)")

            let confidenceLabel: Swift.String
            switch result.confidence {
            case .high:
                confidenceLabel = Console.Style.success.apply(
                    to: "HIGH",
                    capability: cap
                )

            case .medium:
                confidenceLabel = Console.Style.warning.apply(
                    to: "MEDIUM",
                    capability: cap
                )

            case .low:
                confidenceLabel = Console.Style.warning.apply(
                    to: "LOW",
                    capability: cap
                )

            case .inconclusive:
                confidenceLabel = Console.Style.error.apply(
                    to: "INCONCLUSIVE",
                    capability: cap
                )
            }
            lines.append("    Confidence: \(confidenceLabel)")

            if !result.ambiguousWith.isEmpty {
                let alt = result.ambiguousWith.map(\.rawValue).joined(separator: ", ")
                lines.append("    Ambiguous with: \(alt)")
            }
        }

        if !result.reasons.isEmpty {
            lines.append("")
            lines.append("  Reasons:")
            for reason in result.reasons {
                lines.append("    • \(reason)")
            }
        }

        lines.append("")
        lines.append("  Measurements:")
        for point in points {
            let size = Swift.String(point.size)
            let duration = point.metric.formatted(
                Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())
            )
            lines.append("    n=\(size)  →  \(duration)")
        }

        if !evidence.growthRatios.isEmpty {
            lines.append("")
            lines.append("  Growth Ratios:")
            let ratioStrs = evidence.growthRatios.map {
                $0.formatted(Formatter::Formatter.Number(fractionDigits: 2))
            }
            lines.append("    [\(ratioStrs.joined(separator: ", "))]")
        }

        let topN = Swift.min(evidence.candidates.count, 3)
        if topN > 0 {
            lines.append("")
            lines.append("  Top Candidates:")
            for candidate in evidence.candidates.prefix(topN) {
                let cR2 = candidate.regression.rSquared.formatted(
                    Formatter::Formatter.Number(fractionDigits: 4)
                )
                lines.append("    \(candidate.complexity.rawValue)  R² = \(cR2)")
            }
        }

        if let comparison = baselineComparison {
            lines.append("")
            lines.append("  Baseline Comparison:")
            let prevClass = comparison.previous.complexity?.rawValue ?? "inconclusive"
            let currClass = comparison.current.complexity?.rawValue ?? "inconclusive"
            lines.append(
                "    Previous: \(prevClass) (k=\(comparison.previous.exponent.formatted(Formatter::Formatter.Number(fractionDigits: 3))))"
            )
            lines.append(
                "    Current:  \(currClass) (k=\(comparison.current.exponent.formatted(Formatter::Formatter.Number(fractionDigits: 3))))"
            )

            if comparison.regressed {
                let label = Console.Style.error.apply(
                    to: "REGRESSION — class worsened from \(prevClass) to \(currClass)",
                    capability: cap
                )
                lines.append("    \(label)")
            } else if comparison.improved {
                let label = Console.Style.success.apply(
                    to: "IMPROVED — class improved from \(prevClass) to \(currClass)",
                    capability: cap
                )
                lines.append("    \(label)")
            } else if comparison.drift(exceeds: 0.3) {
                let drift = comparison.drift.formatted(
                    Formatter::Formatter.Number(fractionDigits: 3)
                )
                let label = Console.Style.warning.apply(
                    to: "DRIFT — exponent shifted by \(drift)",
                    capability: cap
                )
                lines.append("    \(label)")
            } else {
                lines.append("    NO CHANGE")
            }
        }

        return lines.joined(separator: "\n")
    }

    /// Structured JSON block delimited for AI agent parsing.
    public func json() -> Swift.String {
        let evidence = result.evidence
        var json: [Swift.String] = []
        json.append("<!-- COMPLEXITY_DIAGNOSTIC_BEGIN -->")
        json.append("{")

        json.append("  \"exponent\": {")
        json.append(
            "    \"k\": \(evidence.exponent.value.formatted(Formatter::Formatter.Number(fractionDigits: 4))),"
        )
        json.append(
            "    \"r_squared\": \(evidence.exponent.fit.rSquared.formatted(Formatter::Formatter.Number(fractionDigits: 4)))"
        )
        json.append("  },")

        if let best = result.best {
            json.append("  \"best\": {")
            json.append("    \"class\": \(_jsonString(best.complexity.rawValue)),")
            json.append(
                "    \"r_squared\": \(best.regression.rSquared.formatted(Formatter::Formatter.Number(fractionDigits: 4)))"
            )
            json.append("  },")
        } else {
            json.append("  \"best\": null,")
        }

        json.append("  \"confidence\": \(_jsonString("\(result.confidence)")),")

        let ambStr = result.ambiguousWith.map { _jsonString($0.rawValue) }.joined(separator: ", ")
        json.append("  \"ambiguous_with\": [\(ambStr)],")

        let reasonStr = result.reasons.map { _jsonString("\($0)") }.joined(separator: ", ")
        json.append("  \"reasons\": [\(reasonStr)],")

        json.append("  \"candidates\": [")
        for (i, c) in evidence.candidates.enumerated() {
            let comma = i == evidence.candidates.indices.last ? "" : ","
            json.append(
                "    {\"class\": \(_jsonString(c.complexity.rawValue)), \"r_squared\": \(c.regression.rSquared.formatted(Formatter::Formatter.Number(fractionDigits: 4)))}\(comma)"
            )
        }
        json.append("  ],")

        json.append("  \"points\": [")
        for (i, p) in points.enumerated() {
            let comma = i == points.indices.last ? "" : ","
            json.append(
                "    {\"size\": \(p.size), \"seconds\": \(p.metric.in.seconds.formatted(Formatter::Formatter.Number(fractionDigits: 6)))}\(comma)"
            )
        }
        json.append("  ],")

        let ratioStr = evidence.growthRatios.map {
            $0.formatted(Formatter::Formatter.Number(fractionDigits: 3))
        }.joined(
            separator: ", "
        )
        json.append("  \"growth_ratios\": [\(ratioStr)],")

        if let comparison = baselineComparison {
            json.append("  \"baseline\": {")
            if let prevClass = comparison.previous.complexity {
                json.append("    \"previous_class\": \(_jsonString(prevClass.rawValue)),")
            } else {
                json.append("    \"previous_class\": null,")
            }
            json.append(
                "    \"previous_exponent\": \(comparison.previous.exponent.formatted(Formatter::Formatter.Number(fractionDigits: 4))),"
            )
            json.append(
                "    \"exponent_drift\": \(comparison.drift.formatted(Formatter::Formatter.Number(fractionDigits: 4))),"
            )
            json.append("    \"class_regressed\": \(comparison.regressed),")
            json.append("    \"is_regression\": \(comparison.isRegression)")
            json.append("  }")
        } else {
            json.append("  \"baseline\": null")
        }

        json.append("}")
        json.append("<!-- COMPLEXITY_DIAGNOSTIC_END -->")

        return json.joined(separator: "\n")
    }

    private func _jsonString(_ s: Swift.String) -> Swift.String {
        var result = "\""
        for c in s {
            switch c {
            case "\\": result += "\\\\"
            case "\"": result += "\\\""
            case "\n": result += "\\n"
            default: result.append(c)
            }
        }
        result += "\""
        return result
    }
}
