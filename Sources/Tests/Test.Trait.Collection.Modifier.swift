public import Cardinal
import Dependency
public import Sample

extension Test.Trait.Collection {
    @frozen public struct Modifier: Sendable {
        internal let _apply: @Sendable (inout Test.Trait.Collection) -> Void

        package let _provideScope:
            (
                @Sendable @concurrent (
                    // swift-linter:disable:next untyped throws
                    // REASON: the closure of `TestScoping.provideScope`, which Swift Testing declares with untyped throws.
                    @Sendable @concurrent () async throws -> Void
                        // swift-linter:disable:next untyped throws
                        // REASON: the closure of `TestScoping.provideScope`, which Swift Testing declares with untyped throws.
                ) async throws -> Void
            )?

        public init(_ apply: @escaping @Sendable (inout Test.Trait.Collection) -> Void) {
            self._apply = apply
            self._provideScope = nil
        }

        package init(
            apply: @escaping @Sendable (inout Test.Trait.Collection) -> Void,
            provideScope:
                @escaping @Sendable @concurrent (
                    // swift-linter:disable:next untyped throws
                    // REASON: the closure of `TestScoping.provideScope`, which Swift Testing declares with untyped throws.
                    @Sendable @concurrent () async throws -> Void
                        // swift-linter:disable:next untyped throws
                        // REASON: the closure of `TestScoping.provideScope`, which Swift Testing declares with untyped throws.
                ) async throws -> Void
        ) {
            self._apply = apply
            self._provideScope = provideScope
        }
    }
}

extension Test.Trait.Collection.Modifier {
    public func apply(to collection: inout Test.Trait.Collection) {
        _apply(&collection)
    }
}

extension Test.Trait.Collection.Modifier {
    public static func time(limit duration: Swift.Duration) -> Self {
        Self { $0[Test.Trait.Timeout.self] = duration }
    }

    public static func tag(_ name: Swift.String) -> Self {
        Self { collection in
            var tags = collection[Test.Trait.Tag.self]
            tags.insert(name)
            collection[Test.Trait.Tag.self] = tags
        }
    }

    public static func enabled(if condition: @autoclosure () -> Bool, _ comment: Test.Text? = nil) -> Self {
        let isEnabled = condition()
        return Self { $0[Test.Trait.Enabled.self] = .init(isEnabled: isEnabled, comment: comment) }
    }

    public static func disabled(_ comment: Test.Text? = nil) -> Self {
        Self { $0[Test.Trait.Enabled.self] = .init(isEnabled: false, comment: comment) }
    }

    public static func bug(_ id: Swift.String, _ comment: Test.Text? = nil) -> Self {
        Self { $0[Test.Trait.Bug.self] = .init(id: id, comment: comment) }
    }

    public static var serialized: Self {
        Self { $0[Test.Trait.Serialized.self] = true }
    }

    public static var exclusive: Self {
        exclusive(group: Test.Trait.Exclusive.globalGroup)
    }

    public static func exclusive(group: Swift.String) -> Self {
        Self { $0[Test.Trait.Exclusive.self] = .init(group: group) }
    }

    public static func timed(
        iterations: Cardinal = 10,
        warmup: Cardinal = 0,
        threshold: Swift.Duration? = nil,
        metric: Test.Benchmark.Metric = .median,
        // swift-linter:disable:next bool public parameter
        // REASON: the flag of Test.Trait.timed(trackAllocations:) on test's main, which this modifier mirrors; it follows test's Test.Benchmark.Allocations when that branch lands.
        trackAllocations: Bool = false,
        baselineTolerance: Double? = nil
    ) -> Self {
        Self {
            $0[Test.Trait.Timed.self] = .init(
                iteration: .init(count: iterations, warmup: warmup),
                evaluation: .init(
                    threshold: threshold,
                    metric: metric,
                    baselineTolerance: baselineTolerance,
                    trackAllocations: trackAllocations
                )
            )
        }
    }
}

extension Test.Trait.Collection.Modifier {
    public static func snapshots(configuration: Test.Snapshot.Configuration) -> Self {
        Self(
            apply: { collection in
                collection[Test.Trait.Snapshot.self] = Test.Trait.Snapshot(
                    configuration: configuration
                )
            },
            provideScope: { function in
                try await Dependency.Scope.with(
                    { $0[Test.Snapshot.Configuration.Key.self] = configuration },
                    operation: function
                )
            }
        )
    }

    public static func snapshots(record recording: Test.Snapshot.Recording) -> Self {
        .snapshots(configuration: .init(recording: recording))
    }
}

extension Test.Trait.Collection.Modifier {

    @available(*, deprecated, message: "iterations: and warmup: are Cardinal")
    @_disfavoredOverload
    public static func timed<Iterations: BinaryInteger, Warmup: BinaryInteger>(
        iterations: Iterations? = Int?.none,
        warmup: Warmup? = Int?.none,
        threshold: Swift.Duration? = nil,
        metric: Test.Benchmark.Metric = .median,
        // swift-linter:disable:next bool public parameter
        // REASON: the flag of Test.Trait.timed(trackAllocations:) on test's main, which this modifier mirrors; it follows test's Test.Benchmark.Allocations when that branch lands.
        trackAllocations: Bool = false,
        baselineTolerance: Double? = nil
    ) -> Self {
        timed(
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            threshold: threshold,
            metric: metric,
            trackAllocations: trackAllocations,
            baselineTolerance: baselineTolerance
        )
    }
}
