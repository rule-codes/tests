import Dependency
import JSON
import Kernel
import Standard_Library_Extensions
import Tree_Keyed

extension Test {
    @frozen public struct Runner: Sendable {
        public let reporter: Reporter

        public var scopeProviders: [Test.Trait.Scope.Provider] = [.timed, .timeLimit, .exclusive, .snapshot]

        public var postRunActions: [@Sendable () async -> Void] = []

        public init(reporter: Reporter) {
            self.reporter = reporter
        }
    }
}

extension Test.Runner {
    public func run(_ plan: Test.Plan) async -> Result {
        await run(plan, concurrency: .automatic)
    }

    public func run(_ plan: Test.Plan, concurrency: Concurrency) async -> Result {
        let sink = reporter.sink()
        let sender = sink.sender

        let startTime = Clock::Clock.Continuous.now

        await sender.send(Test.Event(kind: .run.started, elapsed: .zero))
        await sender.send(Test.Event(kind: .planCreated, elapsed: elapsed(since: startTime)))

        await sender.send(
            Test.Event(
                kind: .plan,
                elapsed: elapsed(since: startTime),
                payload: Self.planJSON(plan).serialize()
            )
        )

        let counters: Counters =
            if let root = plan.tree.root {
                await walk(
                    plan.tree,
                    at: root,
                    concurrency: concurrency,
                    sender: sender,
                    startTime: startTime
                )
            } else {
                Counters()
            }

        await sender.send(Test.Event(kind: .run.ended, elapsed: elapsed(since: startTime)))

        let diagnostics = Tests.Diagnostic.Collector.shared.drain()
        for diagnostic in diagnostics {
            print(diagnostic.formatted())

            await sender.send(
                Test.Event(
                    kind: .performance,
                    elapsed: elapsed(since: startTime),
                    payload: diagnostic.json()
                )
            )
        }

        if !diagnostics.isEmpty {
            Tests.Diagnostic.summary(diagnostics)

            await sender.send(
                Test.Event(
                    kind: .benchmarks,
                    elapsed: elapsed(since: startTime)
                )
            )
        }

        await sender.send(
            Test.Event(
                kind: .summary,
                elapsed: elapsed(since: startTime),
                payload: Self.summaryJSON(counters, elapsed: elapsed(since: startTime)).serialize()
            )
        )

        for action in postRunActions {
            await action()
        }

        await sink.finish()

        return Result(passed: counters.passed, failed: counters.failed, skipped: counters.skipped)
    }

    private func walk(
        _ tree: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, Swift.String>>,
        at position: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, Swift.String>>.Position,
        concurrency: Concurrency,
        sender: Test.Reporter.Sink.Sender,
        startTime: Clock::Clock.Continuous.Instant
    ) async -> Counters {
        switch tree.peek(at: position) as Test.Plan.Node?? {
        case nil:
            return Counters()

        case .some(nil):
            return await dispatch(
                tree,
                childrenOf: position,
                concurrency: concurrency,
                traits: nil,
                sender: sender,
                startTime: startTime
            )

        case .some(.some(let node)):
            let traits = node.traits

            if !isEnabled(traits) {
                await sender.send(
                    Test.Event(
                        id: node.id,
                        kind: .test.skipped,
                        elapsed: elapsed(since: startTime),
                        reason: reason(disabled: traits)
                    )
                )
                return Counters(passed: 0, failed: 0, skipped: 1)
            }

            guard node.body != nil else {
                await sender.send(
                    Test.Event(
                        id: node.id,
                        kind: .test.started,
                        elapsed: elapsed(since: startTime)
                    )
                )

                let counters = await dispatch(
                    tree,
                    childrenOf: position,
                    concurrency: concurrency,
                    traits: traits,
                    sender: sender,
                    startTime: startTime
                )

                await sender.send(
                    Test.Event(
                        id: node.id,
                        kind: .test.ended,
                        elapsed: elapsed(since: startTime),
                        result: counters.failed > 0 ? .failed : .passed
                    )
                )

                return counters
            }
            return await execute(
                node,
                traits: traits,
                sender: sender,
                startTime: startTime
            )
        }
    }

    private func dispatch(
        _ tree: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, Swift.String>>,
        childrenOf position: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, Swift.String>>.Position,
        concurrency: Concurrency,
        traits: Test.Trait.Collection?,
        sender: Test.Reporter.Sink.Sender,
        startTime: Clock::Clock.Continuous.Instant
    ) async -> Counters {
        guard let children = tree.children(of: position), !children.isEmpty else {
            return Counters()
        }

        let effective: Concurrency
        effective =
            if let traits, traits[Test.Trait.Serialized.self] {
                .serial
            } else {
                concurrency
            }

        switch effective {
        case .serial:
            let sorted = children.sorted { a, b in
                let aLoc = sourceLocation(of: a.position, in: tree)
                let bLoc = sourceLocation(of: b.position, in: tree)
                if let aLoc, let bLoc { return aLoc < bLoc }
                return a.key < b.key
            }
            var counters = Counters()
            for (_, childPos) in sorted {
                counters += await walk(
                    tree,
                    at: childPos,
                    concurrency: effective,
                    sender: sender,
                    startTime: startTime
                )
            }
            return counters

        case .automatic:
            return await withTaskGroup(of: Counters.self, returning: Counters.self) { group in
                for (_, childPos) in children {
                    group.addTask {
                        await walk(
                            tree,
                            at: childPos,
                            concurrency: effective,
                            sender: sender,
                            startTime: startTime
                        )
                    }
                }
                var counters = Counters()
                for await childCounters in group {
                    counters += childCounters
                }
                return counters
            }

        case .limited(let maxConcurrent):
            return await withTaskGroup(of: Counters.self, returning: Counters.self) { group in
                var counters = Counters()
                var inFlight = 0
                var childIter = children.makeIterator()

                while inFlight < maxConcurrent, let (_, childPos) = childIter.next() {
                    group.addTask {
                        await walk(
                            tree,
                            at: childPos,
                            concurrency: effective,
                            sender: sender,
                            startTime: startTime
                        )
                    }
                    inFlight += 1
                }

                for await childCounters in group {
                    counters += childCounters
                    inFlight -= 1
                    if let (_, childPos) = childIter.next() {
                        group.addTask {
                            await walk(
                                tree,
                                at: childPos,
                                concurrency: effective,
                                sender: sender,
                                startTime: startTime
                            )
                        }
                        inFlight += 1
                    }
                }

                return counters
            }
        }
    }

    private func execute(
        _ node: Test.Plan.Node,
        traits: Test.Trait.Collection,
        sender: Test.Reporter.Sink.Sender,
        startTime: Clock::Clock.Continuous.Instant
    ) async -> Counters {
        await sender.send(
            Test.Event(
                id: node.id,
                kind: .test.started,
                elapsed: elapsed(since: startTime)
            )
        )

        guard let body = node.body else {
            preconditionFailure("only test nodes are executed")
        }
        let entry = Test.Plan.Entry(
            id: node.id,
            modifiers: node.modifiers,
            body: body
        )

        let collector = Test.Expectation.Collector()
        var bodyThrew = false

        let testResult: Test.Event.Result
        do throws(Self.Error) {
            try await Test.Expectation.Collector.with(collector) { () async throws(Self.Error) in
                try await run(entry, traits: traits)
            }
        } catch {
            bodyThrew = true

            let isRequirementFailure: Bool =
                if case .bodyFailed(.requirementFailed) = error {
                    true
                } else {
                    false
                }

            if !isRequirementFailure {
                await sender.send(
                    Test.Event(
                        id: node.id,
                        kind: .issueRecorded,
                        elapsed: elapsed(since: startTime),
                        issue: Test.Issue(
                            kind: .errorCaught(
                                type: Swift.String(describing: type(of: error)),
                                description: Test.Text(Swift.String(describing: error))
                            ),
                            sourceLocation: entry.id.sourceLocation
                        )
                    )
                )
            }
        }

        let expectations = collector.drain()
        let hasExpectationFailures = expectations.contains(where: \.isFailing)

        for expectation in expectations {
            await sender.send(
                Test.Event(
                    id: node.id,
                    kind: .expectationChecked,
                    elapsed: elapsed(since: startTime),
                    expectation: expectation
                )
            )

            if expectation.isFailing {
                await sender.send(
                    Test.Event(
                        id: node.id,
                        kind: .issueRecorded,
                        elapsed: elapsed(since: startTime),
                        issue: Test.Issue(
                            kind: .expectationFailed(expectation.id),
                            sourceLocation: expectation.expression.sourceLocation
                        )
                    )
                )
            }
        }

        testResult =
            if bodyThrew || hasExpectationFailures {
                .failed
            } else {
                .passed
            }

        await sender.send(
            Test.Event(
                id: node.id,
                kind: .test.ended,
                elapsed: elapsed(since: startTime),
                result: testResult
            )
        )

        return testResult == .passed
            ? Counters(passed: 1, failed: 0, skipped: 0)
            : Counters(passed: 0, failed: 1, skipped: 0)
    }

    private func elapsed(since start: Clock::Clock.Continuous.Instant) -> Swift.Duration {
        Clock::Clock.Continuous.now.offset - start.offset
    }

    private func isEnabled(_ traits: Test.Trait.Collection) -> Bool {
        guard let enabled = traits[Test.Trait.Enabled.self] else {
            return true
        }
        return enabled.isEnabled
    }

    private func reason(disabled traits: Test.Trait.Collection) -> Test.Text? {
        traits[Test.Trait.Enabled.self].flatMap { !$0.isEnabled ? $0.comment : nil }
    }

    private func sourceLocation(
        of position: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, Swift.String>>.Position,
        in tree: __Tree<__TreeColumn.Keyed<Test.Plan.Node?, Swift.String>>
    ) -> Source.Location? {
        switch tree.peek(at: position) as Test.Plan.Node?? {
        case .some(.some(let node)): node.id.sourceLocation
        default: nil
        }
    }

    private func run(_ entry: Test.Plan.Entry, traits: Test.Trait.Collection) async throws(Error) {
        let providers = self.scopeProviders
            .filter { $0.shouldActivate(traits) }
            .sorted { $0.priority < $1.priority }

        var chain: @Sendable () async throws(Error) -> Void = { () async throws(Error) in
            do throws(Test.Body.Error) {
                try await entry.body.run()
            } catch {
                let bodyError = error
                throw Error.bodyFailed(bodyError)
            }
        }

        for provider in providers.reversed() {
            let inner = chain
            chain = { () async throws(Error) in
                try await provider.provide(entry, traits, inner)
            }
        }

        try await chain()
    }
}

extension Test.Runner {
    fileprivate static func planJSON(_ plan: Test.Plan) -> JSON {
        let git = Test.Git.capture()
        let env = Test.Environment.capture()

        let tests: [JSON] = plan.entries.map { entry in
            .object([
                ("id", .string(entry.id.fullyQualifiedName)),
                ("module", .string(entry.id.module)),
                ("suite", entry.id.suite.map { .string($0) } ?? .null),
                ("name", .string(entry.id.name)),
            ])
        }

        return .object([
            (
                "git",
                .object([
                    ("sha", git.sha.map { .string($0) } ?? .null),
                    ("branch", git.branch.map { .string($0) } ?? .null),
                    ("dirty", git.dirty.map { .bool($0) } ?? .null),
                ])
            ),
            ("environment", env.json),
            ("tests", .array(tests)),
            (
                "counts",
                .object([
                    ("discovered", .number(plan.count))
                ])
            ),
        ])
    }

    private static func summaryJSON(_ counters: Counters, elapsed: Swift.Duration) -> JSON {
        .object([
            ("duration_seconds", .number(elapsed.in.seconds)),
            (
                "counts",
                .object([
                    ("passed", .number(counters.passed)),
                    ("failed", .number(counters.failed)),
                    ("skipped", .number(counters.skipped)),
                ])
            ),
        ])
    }
}

extension Test.Runner {
    fileprivate struct Counters: Sendable {
        var passed: Int = 0
        var failed: Int = 0
        var skipped: Int = 0
    }
}

extension Test.Runner {
    @frozen public enum Concurrency: Sendable {
        case automatic

        case serial

        case limited(Int)
    }
}

extension Test.Runner {
    @frozen public struct Result: Sendable {
        public let passed: Int

        public let failed: Int

        public let skipped: Int
    }
}

extension Test.Runner.Result {
    public var total: Int {
        passed + failed + skipped
    }

    public var hasFailures: Bool {
        failed > 0
    }

    public var allPassed: Bool {
        failed == 0
    }
}

extension Test.Runner {
    public typealias Error = Test.Trait.Scope.Provider.Error
}

extension Test.Runner.Counters {

    static func + (lhs: Self, rhs: Self) -> Self {
        Self(
            passed: lhs.passed + rhs.passed,
            failed: lhs.failed + rhs.failed,
            skipped: lhs.skipped + rhs.skipped
        )
    }

    static func += (lhs: inout Self, rhs: Self) {
        lhs = lhs + rhs
    }
}
