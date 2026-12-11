public import Test

extension Tests.Complexity {
    @frozen public struct Result: Sendable {
        public let evidence: Test.Benchmark.Complexity.Evidence

        public let best: Test.Benchmark.Complexity.Candidate.Fit?

        public let confidence: Confidence

        public let ambiguousWith: [Test.Benchmark.Complexity.Class]

        public let reasons: [Reason]

        public init(
            evidence: Test.Benchmark.Complexity.Evidence,
            best: Test.Benchmark.Complexity.Candidate.Fit?,
            confidence: Confidence,
            ambiguousWith: [Test.Benchmark.Complexity.Class],
            reasons: [Reason]
        ) {
            self.evidence = evidence
            self.best = best
            self.confidence = confidence
            self.ambiguousWith = ambiguousWith
            self.reasons = reasons
        }
    }
}

extension Tests.Complexity.Result {
    public func isCompatible(
        with candidate: Test.Benchmark.Complexity.Class
    ) -> Bool {
        if best?.complexity == candidate { return true }
        if ambiguousWith.contains(candidate) { return true }
        return false
    }

    public func isNoWorseThan(
        _ bound: Test.Benchmark.Complexity.Class
    ) -> Bool {
        guard let best else { return false }
        if best.complexity > bound { return false }
        return ambiguousWith.allSatisfy { $0 <= bound }
    }
}
