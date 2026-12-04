import Test

extension Tests.Complexity.Baseline {
    /// Comparison between a stored baseline and the current analysis result.
    ///
    /// Detects three kinds of changes:
    /// - **Class regression**: complexity class worsened (e.g., linear -> quadratic)
    /// - **Exponent drift**: continuous exponent shifted significantly
    /// - **Confidence degradation**: confidence level dropped
    public struct Comparison: Sendable {
        /// The stored baseline.
        public let previous: Tests.Complexity.Baseline

        /// The current result as a baseline snapshot.
        public let current: Tests.Complexity.Baseline

        public init(
            previous: Tests.Complexity.Baseline,
            current: Tests.Complexity.Baseline
        ) {
            self.previous = previous
            self.current = current
        }
    }
}

extension Tests.Complexity.Baseline.Comparison {
    /// Whether the complexity class worsened.
    ///
    /// A regression means the current best class is strictly worse
    /// (higher growth rate) than the baseline. If either is `nil`
    /// (inconclusive), this returns `false` — inconclusiveness is
    /// reported separately.
    public var regressed: Bool {
        guard let prev = previous.complexity,
            let curr = current.complexity
        else { return false }
        return curr > prev
    }

    /// Whether the complexity class improved.
    public var improved: Bool {
        guard let prev = previous.complexity,
            let curr = current.complexity
        else { return false }
        return curr < prev
    }

    /// Whether the complexity class changed at all.
    public var changed: Bool {
        previous.complexity != current.complexity
    }

    /// Absolute change in the continuous exponent (current - previous).
    public var drift: Double {
        current.exponent - previous.exponent
    }

    /// Whether the exponent drifted by more than the given tolerance.
    public func drift(exceeds tolerance: Double) -> Bool {
        Swift.abs(drift) > tolerance
    }

    /// Whether the confidence level degraded.
    public var confidenceDegraded: Bool {
        current.confidence.order < previous.confidence.order
    }

    /// Whether any regression signal is present.
    ///
    /// Returns `true` if the class regressed OR the exponent drifted
    /// upward by more than 0.3 (default tolerance).
    public var isRegression: Bool {
        regressed || drift > 0.3
    }
}

extension Tests.Complexity.Baseline.Comparison {
    @available(*, deprecated, renamed: "regressed")
    public var classRegressed: Bool { regressed }

    @available(*, deprecated, renamed: "improved")
    public var classImproved: Bool { improved }

    @available(*, deprecated, renamed: "changed")
    public var classChanged: Bool { changed }

    @available(*, deprecated, renamed: "drift")
    public var exponentDrift: Double { drift }

    @available(*, deprecated, renamed: "drift(exceeds:)")
    public func exponentDriftExceeds(_ tolerance: Double) -> Bool { drift(exceeds: tolerance) }
}
