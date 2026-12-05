public import Test

extension Tests.Complexity {
    /// Stored complexity baseline for regression detection.
    ///
    /// Captures the essential classification data from a complexity analysis
    /// run. Stored as JSON and compared against subsequent runs to detect
    /// complexity regressions (e.g., O(n) degrading to O(n^2)).
    public struct Baseline: Sendable {
        /// The best complexity class, or `nil` if inconclusive.
        public let complexity: Test.Benchmark.Complexity.Class?

        /// The continuous exponent from log-log regression.
        public let exponent: Double

        /// The confidence level of the classification.
        public let confidence: Confidence

        /// R-squared of the best candidate fit.
        public let rSquared: Double?

        public init(
            complexity: Test.Benchmark.Complexity.Class?,
            exponent: Double,
            confidence: Confidence,
            rSquared: Double?
        ) {
            self.complexity = complexity
            self.exponent = exponent
            self.confidence = confidence
            self.rSquared = rSquared
        }

        /// Constructs a baseline from a complexity analysis result.
        public init(result: Result) {
            self.complexity = result.best?.complexity
            self.exponent = result.evidence.exponent.value
            self.confidence = result.confidence
            self.rSquared = result.best?.regression.rSquared
        }
    }
}

extension Tests.Complexity.Baseline {
    @available(*, deprecated, renamed: "init(complexity:exponent:confidence:rSquared:)")
    public init(
        bestClass: Test.Benchmark.Complexity.Class?,
        exponent: Double,
        confidence: Tests.Complexity.Confidence,
        bestRSquared: Double?
    ) {
        self.init(complexity: bestClass, exponent: exponent, confidence: confidence, rSquared: bestRSquared)
    }

    @available(*, deprecated, renamed: "complexity")
    public var bestClass: Test.Benchmark.Complexity.Class? { complexity }

    @available(*, deprecated, renamed: "rSquared")
    public var bestRSquared: Double? { rSquared }
}
