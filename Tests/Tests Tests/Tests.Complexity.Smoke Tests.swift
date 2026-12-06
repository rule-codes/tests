//
//  Tests.Complexity.Smoke Tests.swift
//  swift-tests
//
//  End-to-end smoke test: real workloads through the full
//  analyze → evidence → classify pipeline.
//

import Testing
import Tests

extension `Tests.Complexity Tests` {
    @Suite(.serialized)
    struct Smoke {
        @Suite(.serialized) struct Performance {}
    }
}

extension `Tests.Complexity Tests`.Smoke.Performance {

    @Test
    func `array sort is no worse than quadratic`() {
        let diagnostic = Tests.Complexity.analyze(
            sizes: [
                500, 1_000, 2_000, 5_000, 10_000,
                20_000, 50_000, 100_000, 200_000, 500_000,
            ],
            warmup: 1,
            iterations: 3,
            diagnostic: .unprinted
        ) { n in
            var array = (0..<n).map { _ in Int.random(in: 0..<n) }
            array.sort()
        }

        let result = diagnostic.result
        #expect(result.confidence != .inconclusive)
        #expect(result.isNoWorseThan(.quadratic))
        #expect(result.evidence.exponent.value > 0.8)
        #expect(result.evidence.exponent.value < 2.5)
    }

    @Test
    func `linear scan is no worse than quadratic`() {
        let scan = `Tests.Complexity Tests`.Smoke.Scan(count: 30_000_000)
        defer { scan.report() }

        let diagnostic = Tests.Complexity.analyze(
            sizes: [
                1_000, 3_000, 10_000, 30_000, 100_000,
                300_000, 1_000_000, 3_000_000, 10_000_000, 30_000_000,
            ],
            warmup: 1,
            iterations: 3,
            diagnostic: .printed
        ) { n in
            scan(n)
        }

        let result = diagnostic.result
        #expect(result.confidence != .inconclusive)
        #expect(result.isNoWorseThan(.quadratic))
        #expect(result.evidence.exponent.value > 0.5)
        #expect(result.evidence.exponent.value < 1.5)
    }

    @Test
    func `async linear scan is no worse than quadratic`() async {
        let scan = `Tests.Complexity Tests`.Smoke.Scan(count: 30_000_000)
        defer { scan.report() }

        let diagnostic = await Tests.Complexity.analyze(
            sizes: [
                1_000, 3_000, 10_000, 30_000, 100_000,
                300_000, 1_000_000, 3_000_000, 10_000_000, 30_000_000,
            ],
            warmup: 1,
            iterations: 3,
            diagnostic: .printed
        ) { (n: Int) async in
            scan(n)
        }

        let result = diagnostic.result
        #expect(result.confidence != .inconclusive)
        #expect(result.isNoWorseThan(.quadratic))
        #expect(result.evidence.exponent.value > 0.5)
        #expect(result.evidence.exponent.value < 1.5)
    }
}
