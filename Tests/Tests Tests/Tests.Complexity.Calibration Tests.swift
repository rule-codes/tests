import Numeric
import Testing
import Tests_Test_Support

private typealias SUT = Test::Test

extension `Tests.Complexity Tests`.Test {
    @Suite struct Calibration {
        @Suite struct Unit {}
    }
}

extension `Tests.Complexity Tests`.Test.Calibration {
    static let sizes = [
        100, 300, 1_000, 3_000, 10_000,
        30_000, 100_000, 300_000, 1_000_000, 3_000_000,
    ]

    fileprivate static let classes: [SUT.Benchmark.Complexity.Class] = [
        .constant, .logarithmic, .linear, .linearithmic, .quadratic, .cubic,
    ]

    fileprivate static func evidence(
        _ transform: (Double) -> Double
    ) -> SUT.Benchmark.Complexity.Evidence {
        let points: [(size: Int, metric: Swift.Duration)] = sizes.map { n in
            let seconds = transform(Double(n))
            return (size: n, metric: Swift.Duration.seconds(seconds))
        }
        return SUT.Benchmark.Complexity.evidence(from: points, classes: classes)
    }
}

extension `Tests.Complexity Tests`.Test.Calibration.Unit {

    @Test
    func `O(1) constant`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { _ in 0.005 }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .constant)
        #expect(result.confidence == .high)
    }

    @Test
    func `O(sqrt n) square root with default policy flags inconsistency`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in 1e-6 * n.squareRoot() }
        let result = Tests.Complexity.classify(evidence)

        #expect(abs(evidence.exponent.value - 0.5) < 0.1)
        if result.best != nil {
            let hasInconsistency = result.reasons.contains(.inconsistentSignals)
            let isLowConfidence = result.confidence == .low || result.confidence == .medium
            #expect(hasInconsistency || isLowConfidence)
        }
    }

    @Test
    func `O(sqrt n) with squareRoot in candidates classifies correctly`() {
        let classesWithSqrt = `Tests.Complexity Tests`.Test.Calibration.classes + [.squareRoot]
        let points: [(size: Int, metric: Swift.Duration)] = `Tests.Complexity Tests`.Test.Calibration.sizes.map {
            n in
            (size: n, metric: Swift.Duration.seconds(1e-6 * Double(n).squareRoot()))
        }
        let evidence = SUT.Benchmark.Complexity.evidence(
            from: points,
            classes: classesWithSqrt
        )
        var policy = Tests.Complexity.Policy.default
        policy.candidates.append(.squareRoot)

        let result = Tests.Complexity.classify(evidence, under: policy)

        #expect(result.best?.complexity == .squareRoot)
        #expect(result.confidence != .inconclusive)
        #expect(abs(evidence.exponent.value - 0.5) < 0.1)
    }

    @Test
    func `O(n) linear`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in 1e-8 * n }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .linear)
        #expect(result.confidence != .inconclusive)
        #expect(abs(evidence.exponent.value - 1.0) < 0.1)
    }

    @Test
    func `O(n squared) quadratic`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in 1e-12 * n * n }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .quadratic)
        #expect(result.confidence != .inconclusive)
        #expect(abs(evidence.exponent.value - 2.0) < 0.1)
    }

    @Test
    func `O(n cubed) cubic`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in 1e-17 * n * n * n }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .cubic)
        #expect(result.confidence != .inconclusive)
        #expect(abs(evidence.exponent.value - 3.0) < 0.1)
    }
}

extension `Tests.Complexity Tests`.Test.Calibration.Unit {

    @Test
    func `O(log n) logarithmic`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in
            1e-4 * Double.math.log2(n)
        }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .logarithmic)
        #expect(result.confidence != .inconclusive)
    }

    @Test
    func `O(n log n) linearithmic`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in
            1e-9 * n * Double.math.log2(n)
        }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best != nil)
        #expect(result.confidence != .inconclusive)
        #expect(
            result.isCompatible(with: .linearithmic)
                || result.isCompatible(with: .linear)
        )
    }
}

extension `Tests.Complexity Tests`.Test.Calibration.Unit {

    @Test
    func `linear vs linearithmic ambiguity is reported`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in 1e-8 * n }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .linear)
        #expect(result.ambiguousWith.contains(.linearithmic))
    }

    @Test
    func `noisy data with 5 percent jitter still classifies`() {
        var seed: UInt64 = 42
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            let noise = 1.0 + 0.05 * (Double(seed >> 33) / Double(UInt32.max) - 0.5)
            return 1e-12 * n * n * noise
        }
        let result = Tests.Complexity.classify(evidence)

        #expect(result.best?.complexity == .quadratic)
        #expect(result.confidence != .inconclusive)
    }

    @Test
    func `exponent cross-validation detects mismatch`() {
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in
            1e-10 * n * n.squareRoot()
        }
        let result = Tests.Complexity.classify(evidence)

        #expect(abs(evidence.exponent.value - 1.5) < 0.1)
        if result.best != nil {
            let hasInconsistency = result.reasons.contains(.inconsistentSignals)
            let isLowConfidence = result.confidence == .low || result.confidence == .medium
            #expect(hasInconsistency || isLowConfidence)
        }
    }

    @Test(arguments: [0.05, 0.10, 0.15, 0.20, 0.25])
    func `quadratic classification robust to noise`(noiseLevel: Double) {
        var seed: UInt64 = 42
        let evidence = `Tests.Complexity Tests`.Test.Calibration.evidence { n in
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            let jitter = 1.0 + noiseLevel * (Double(seed >> 33) / Double(UInt32.max) - 0.5)
            return 1e-12 * n * n * jitter
        }
        let result = Tests.Complexity.classify(evidence)

        if noiseLevel <= 0.15 {
            #expect(result.best?.complexity == .quadratic)
            #expect(result.confidence != .inconclusive)
        }
        #expect(abs(evidence.exponent.value - 2.0) < 0.5 + noiseLevel)
    }
}
