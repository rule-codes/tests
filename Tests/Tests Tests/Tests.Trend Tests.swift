import Testing
import Tests_Test_Support

extension Test::Test.Benchmark.Trend {
    @Suite
    struct `Trend Tests` {
        @Suite struct Unit {}
    }
}

extension Test::Test.Benchmark.Trend.`Trend Tests`.Unit {
    @Test
    func `empty Sequence`() {
        let trend = Test::Test.Benchmark.Trend(mannKendall: [])
        #expect(trend.z == 0.0)
        #expect(trend.interpretation == .none)
    }

    @Test
    func `two Elements`() {
        let trend = Test::Test.Benchmark.Trend(mannKendall: [.seconds(1), .seconds(2)])
        #expect(trend.interpretation == .none)
    }

    @Test
    func `strictly Increasing`() {
        let durations = (1...10).map { Swift.Duration.seconds($0) }
        let trend = Test::Test.Benchmark.Trend(mannKendall: durations)
        #expect(trend.z > 1.96)
        #expect(trend.interpretation == .increasing)
    }

    @Test
    func `strictly Decreasing`() {
        let durations = (1...10).reversed().map { Swift.Duration.seconds($0) }
        let trend = Test::Test.Benchmark.Trend(mannKendall: durations)
        #expect(trend.z < -1.96)
        #expect(trend.interpretation == .decreasing)
    }

    @Test
    func `flat Sequence`() {
        let durations = Array(repeating: Swift.Duration.seconds(5), count: 10)
        let trend = Test::Test.Benchmark.Trend(mannKendall: durations)
        #expect(trend.z == 0.0)
        #expect(trend.interpretation == .none)
    }

    @Test
    func `random No Trend`() {
        let durations: [Swift.Duration] = [
            .seconds(5), .seconds(3), .seconds(7), .seconds(2),
            .seconds(6), .seconds(4), .seconds(8), .seconds(1),
        ]
        let trend = Test::Test.Benchmark.Trend(mannKendall: durations)
        #expect(trend.interpretation == .none)
    }
}
