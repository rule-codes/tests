import Testing
import Tests_Test_Support

extension Test::Test {
    @Suite
    struct `expect Tests` {
        @Suite struct Unit {}
    }
}

// MARK: - Unit

extension Test::Test.`expect Tests`.Unit {

    @Test
    func `a failing expect without a collector is recorded in Swift Testing`() {
        withKnownIssue {
            expect(false)
        }
    }

    @Test
    func `expect registers with collector when present`() {
        let collector = Test::Test.Expectation.Collector()
        Test::Test.Expectation.Collector.with(collector) {
            expect(true)
            expect(false)
        }
        let expectations = collector.drain()
        #expect(expectations.count == 2)
        if expectations.count == 2 {
            #expect(expectations[0].isPassing)
            #expect(expectations[1].isFailing)
        }
    }

    @Test
    func `expect equality registers with collector`() {
        let collector = Test::Test.Expectation.Collector()
        Test::Test.Expectation.Collector.with(collector) {
            expect(1, equals: 1)
            expect(1, equals: 2)
        }
        let expectations = collector.drain()
        #expect(expectations.count == 2)
        if expectations.count == 2 {
            #expect(expectations[0].isPassing)
            #expect(expectations[1].isFailing)
        }
    }

    @Test
    func `expect works without collector`() {
        let result = expect(true)
        #expect(result.isPassing)
    }
}
