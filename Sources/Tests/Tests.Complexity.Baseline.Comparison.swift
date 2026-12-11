import Test

extension Tests.Complexity.Baseline {
    @frozen public struct Comparison: Sendable {
        public let previous: Tests.Complexity.Baseline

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
    public var regressed: Bool {
        guard let prev = previous.complexity,
            let curr = current.complexity
        else { return false }
        return curr > prev
    }

    public var improved: Bool {
        guard let prev = previous.complexity,
            let curr = current.complexity
        else { return false }
        return curr < prev
    }

    public var changed: Bool {
        previous.complexity != current.complexity
    }

    public var drift: Double {
        current.exponent - previous.exponent
    }

    public func drift(exceeds tolerance: Double) -> Bool {
        Swift.abs(drift) > tolerance
    }

    public var confidenceDegraded: Bool {
        current.confidence.order < previous.confidence.order
    }

    public var isRegression: Bool {
        regressed || drift > 0.3
    }
}
