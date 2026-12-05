//
//  Tests.Complexity.Baseline Tests.swift
//  swift-tests
//
//  Tests for complexity baseline construction, comparison, and
//  JSON round-trip serialization.
//

import JSON
import Testing
import Tests_Test_Support

private typealias SUT = Test::Test

enum `Tests.Complexity.Baseline Tests` {}

extension `Tests.Complexity.Baseline Tests` {
    @Suite
    struct Test {
        @Suite struct Construction {}
        @Suite struct `Comparison` {}
        @Suite struct `JSON Round Trip` {}
    }
}

// MARK: - Helpers

extension `Tests.Complexity.Baseline Tests`.Test {
    static let defaultSizes = [
        100, 300, 1_000, 3_000, 10_000,
        30_000, 100_000, 300_000, 1_000_000, 3_000_000,
    ]

    fileprivate static func linearEvidence() -> SUT.Benchmark.Complexity.Evidence {
        let points: [(size: Int, metric: Swift.Duration)] = defaultSizes.map { n in
            (size: n, metric: Swift.Duration.seconds(1e-8 * Double(n)))
        }
        return SUT.Benchmark.Complexity.evidence(
            from: points,
            classes: [.constant, .logarithmic, .linear, .linearithmic, .quadratic, .cubic]
        )
    }

    fileprivate static func quadraticEvidence() -> SUT.Benchmark.Complexity.Evidence {
        let points: [(size: Int, metric: Swift.Duration)] = defaultSizes.map { n in
            let nD = Double(n)
            return (size: n, metric: Swift.Duration.seconds(1e-12 * nD * nD))
        }
        return SUT.Benchmark.Complexity.evidence(
            from: points,
            classes: [.constant, .logarithmic, .linear, .linearithmic, .quadratic, .cubic]
        )
    }
}

// MARK: - Construction

extension `Tests.Complexity.Baseline Tests`.Test.Construction {

    @Test
    func `from linear result captures class and exponent`() {
        let evidence = `Tests.Complexity.Baseline Tests`.Test.linearEvidence()
        let result = Tests.Complexity.classify(evidence)
        let baseline = Tests.Complexity.Baseline(result: result)

        #expect(baseline.complexity == .linear)
        #expect(abs(baseline.exponent - 1.0) < 0.2)
        #expect(baseline.confidence != .inconclusive)
        #expect(baseline.rSquared != nil)
        #expect(baseline.rSquared! > 0.9)
    }

    @Test
    func `from inconclusive result has nil class`() {
        let evidence = `Tests.Complexity.Baseline Tests`.Test.linearEvidence()
        var policy = Tests.Complexity.Policy.default
        policy.minimum.points = 100

        let result = Tests.Complexity.classify(evidence, under: policy)
        let baseline = Tests.Complexity.Baseline(result: result)

        #expect(baseline.complexity == nil)
        #expect(baseline.confidence == .inconclusive)
        #expect(baseline.rSquared == nil)
    }

    @Test
    func `from quadratic result captures quadratic class`() {
        let evidence = `Tests.Complexity.Baseline Tests`.Test.quadraticEvidence()
        let result = Tests.Complexity.classify(evidence)
        let baseline = Tests.Complexity.Baseline(result: result)

        #expect(baseline.complexity == .quadratic)
        #expect(abs(baseline.exponent - 2.0) < 0.2)
    }
}

// MARK: - Comparison

extension `Tests.Complexity.Baseline Tests`.Test.Comparison {

    @Test
    func `class regression detected when class worsens`() {
        let previous = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.0,
            confidence: .high,
            rSquared: 0.99
        )
        let current = Tests.Complexity.Baseline(
            complexity: .quadratic,
            exponent: 2.0,
            confidence: .high,
            rSquared: 0.99
        )

        let comparison = Tests.Complexity.Baseline.Comparison(
            previous: previous,
            current: current
        )

        #expect(comparison.regressed)
        #expect(!comparison.improved)
        #expect(comparison.changed)
        #expect(comparison.isRegression)
    }

    @Test
    func `class improvement detected when class improves`() {
        let previous = Tests.Complexity.Baseline(
            complexity: .quadratic,
            exponent: 2.0,
            confidence: .high,
            rSquared: 0.99
        )
        let current = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.0,
            confidence: .high,
            rSquared: 0.99
        )

        let comparison = Tests.Complexity.Baseline.Comparison(
            previous: previous,
            current: current
        )

        #expect(!comparison.regressed)
        #expect(comparison.improved)
        #expect(comparison.changed)
        #expect(!comparison.isRegression)
    }

    @Test
    func `no change when class and exponent are stable`() {
        let previous = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.05,
            confidence: .high,
            rSquared: 0.99
        )
        let current = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.08,
            confidence: .high,
            rSquared: 0.99
        )

        let comparison = Tests.Complexity.Baseline.Comparison(
            previous: previous,
            current: current
        )

        #expect(!comparison.regressed)
        #expect(!comparison.improved)
        #expect(!comparison.changed)
        #expect(!comparison.isRegression)
        #expect(!comparison.drift(exceeds: 0.3))
    }

    @Test
    func `exponent drift detected without class change`() {
        let previous = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.0,
            confidence: .high,
            rSquared: 0.99
        )
        let current = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.5,
            confidence: .high,
            rSquared: 0.99
        )

        let comparison = Tests.Complexity.Baseline.Comparison(
            previous: previous,
            current: current
        )

        #expect(!comparison.changed)
        #expect(comparison.drift == 0.5)
        #expect(comparison.drift(exceeds: 0.3))
        #expect(comparison.isRegression)
    }

    @Test
    func `confidence degradation detected`() {
        let previous = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.0,
            confidence: .high,
            rSquared: 0.99
        )
        let current = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.0,
            confidence: .low,
            rSquared: 0.90
        )

        let comparison = Tests.Complexity.Baseline.Comparison(
            previous: previous,
            current: current
        )

        #expect(comparison.confidenceDegraded)
    }

    @Test
    func `nil class does not trigger regression`() {
        let previous = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.0,
            confidence: .high,
            rSquared: 0.99
        )
        let current = Tests.Complexity.Baseline(
            complexity: nil,
            exponent: 0.5,
            confidence: .inconclusive,
            rSquared: nil
        )

        let comparison = Tests.Complexity.Baseline.Comparison(
            previous: previous,
            current: current
        )

        // nil class -> classRegressed is false (nil-safety)
        #expect(!comparison.regressed)
        #expect(!comparison.improved)
        #expect(comparison.changed)
    }
}

// MARK: - JSON Round Trip

extension `Tests.Complexity.Baseline Tests`.Test.`JSON Round Trip` {

    @Test
    func `linear baseline survives round trip`() throws {
        let original = Tests.Complexity.Baseline(
            complexity: .linear,
            exponent: 1.05,
            confidence: .high,
            rSquared: 0.9987
        )

        let string = original.json.serialize(layout: .indented)
        let restored = try Tests.Complexity.Baseline(jsonString: string)

        #expect(restored.complexity == .linear)
        #expect(abs(restored.exponent - 1.05) < 0.0001)
        #expect(restored.confidence == .high)
        #expect(restored.rSquared != nil)
        #expect(abs(restored.rSquared! - 0.9987) < 0.0001)
    }

    @Test
    func `inconclusive baseline survives round trip`() throws {
        let original = Tests.Complexity.Baseline(
            complexity: nil,
            exponent: 0.3,
            confidence: .inconclusive,
            rSquared: nil
        )

        let string = original.json.serialize(layout: .indented)
        let restored = try Tests.Complexity.Baseline(jsonString: string)

        #expect(restored.complexity == nil)
        #expect(abs(restored.exponent - 0.3) < 0.0001)
        #expect(restored.confidence == .inconclusive)
        #expect(restored.rSquared == nil)
    }

    @Test
    func `all confidence levels survive round trip`() throws {
        for confidence in [
            Tests.Complexity.Confidence.high,
            .medium,
            .low,
            .inconclusive,
        ] {
            let original = Tests.Complexity.Baseline(
                complexity: .quadratic,
                exponent: 2.0,
                confidence: confidence,
                rSquared: 0.99
            )

            let string = original.json.serialize(layout: .indented)
            let restored = try Tests.Complexity.Baseline(jsonString: string)

            #expect(restored.confidence == confidence)
        }
    }

    @Test
    func `all complexity classes survive round trip`() throws {
        for cls in SUT.Benchmark.Complexity.Class.allCases {
            let original = Tests.Complexity.Baseline(
                complexity: cls,
                exponent: 1.0,
                confidence: .high,
                rSquared: 0.99
            )

            let string = original.json.serialize(layout: .indented)
            let restored = try Tests.Complexity.Baseline(jsonString: string)

            #expect(restored.complexity == cls)
        }
    }
}
