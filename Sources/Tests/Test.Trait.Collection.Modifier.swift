public import Cardinal
import Dependency
public import Sample

extension Test.Trait.Collection {
    /// A closure that sets witness values on a trait collection.
    ///
    /// Modifiers are the transport mechanism for trait declarations.
    /// Each modifier encapsulates the effect of a single trait
    /// (e.g., `.serialized` sets `Serialized.self = true`,
    /// `.time(limit: .seconds(30))` sets `Timeout.self = .seconds(30)`).
    ///
    /// Factory methods on this type mirror the existing `Test.Trait`
    /// factories, providing identical names and parameters.
    public struct Modifier: Sendable {
        /// The closure that mutates the collection.
        internal let _apply: @Sendable (inout Test.Trait.Collection) -> Void

        /// Optional scope provider for Apple Testing integration.
        ///
        /// When present, the `TestScoping` conformance (in the Apple Testing Bridge)
        /// delegates to this closure to inject dependency scope. When absent,
        /// `provideScope` passes through without wrapping.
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

        /// Creates a modifier from a mutation closure.
        ///
        /// - Parameter apply: A closure that sets witness values on the collection.
        public init(_ apply: @escaping @Sendable (inout Test.Trait.Collection) -> Void) {
            self._apply = apply
            self._provideScope = nil
        }

        /// Creates a modifier with both a mutation closure and a scope provider.
        ///
        /// - Parameters:
        ///   - apply: A closure that sets witness values on the collection.
        ///   - provideScope: A closure that wraps test execution with dependency scope.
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
    /// Applies this modifier to the given collection.
    ///
    /// - Parameter collection: The collection to mutate.
    public func apply(to collection: inout Test.Trait.Collection) {
        _apply(&collection)
    }
}

extension Test.Trait.Collection.Modifier {
    /// Sets a time limit for test execution.
    ///
    /// - Parameter duration: The maximum duration for the test.
    public static func time(limit duration: Swift.Duration) -> Self {
        Self { $0[Test.Trait.Timeout.self] = duration }
    }

    /// Adds a tag for filtering and categorization.
    ///
    /// - Parameter name: The tag name.
    public static func tag(_ name: Swift.String) -> Self {
        Self { collection in
            var tags = collection[Test.Trait.Tag.self]
            tags.insert(name)
            collection[Test.Trait.Tag.self] = tags
        }
    }

    /// Sets an enabled condition.
    ///
    /// - Parameters:
    ///   - condition: Whether the test should run.
    ///   - comment: Explanation for why the test is disabled.
    public static func enabled(if condition: @autoclosure () -> Bool, _ comment: Test.Text? = nil) -> Self {
        let isEnabled = condition()
        return Self { $0[Test.Trait.Enabled.self] = .init(isEnabled: isEnabled, comment: comment) }
    }

    /// Disables the test.
    ///
    /// - Parameter comment: Explanation for why the test is disabled.
    public static func disabled(_ comment: Test.Text? = nil) -> Self {
        Self { $0[Test.Trait.Enabled.self] = .init(isEnabled: false, comment: comment) }
    }

    /// Adds a bug reference.
    ///
    /// - Parameters:
    ///   - id: The bug identifier.
    ///   - comment: Additional context.
    public static func bug(_ id: Swift.String, _ comment: Test.Text? = nil) -> Self {
        Self { $0[Test.Trait.Bug.self] = .init(id: id, comment: comment) }
    }

    /// Marks the test for serial execution (not in parallel).
    public static var serialized: Self {
        Self { $0[Test.Trait.Serialized.self] = true }
    }

    /// Marks the test for mutual exclusion within the global group.
    public static var exclusive: Self {
        exclusive(group: Test.Trait.Exclusive.globalGroup)
    }

    /// Marks the test for mutual exclusion within a specific group.
    ///
    /// - Parameter group: The exclusion group name.
    public static func exclusive(group: Swift.String) -> Self {
        Self { $0[Test.Trait.Exclusive.self] = .init(group: group) }
    }

    /// Configures timed benchmark execution.
    ///
    /// - Parameters:
    ///   - iterations: Number of measurement runs (default: 10).
    ///   - warmup: Number of untimed warmup runs (default: 0).
    ///   - threshold: Optional performance budget.
    ///   - metric: Metric to check against threshold (default: .median).
    ///   - trackAllocations: Whether to track memory allocations per iteration (default: false).
    ///   - baselineTolerance: Optional tolerance for baseline regression detection
    ///     (e.g., `0.10` = 10%). When set, baselines are loaded, compared, and
    ///     saved automatically.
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
    /// Creates a modifier that sets snapshot configuration on the trait collection.
    ///
    /// Used in `@Suite` and `#Tests` macro expansions:
    /// ```swift
    /// @Suite(.serialized, .snapshots(configuration: config))
    /// struct MySnapshotTests { }
    /// ```
    ///
    /// - Parameter configuration: The snapshot configuration to apply.
    /// - Returns: A modifier that sets the snapshot recording mode.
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

    /// Creates a modifier that sets snapshot recording mode.
    ///
    /// Shorthand for `.snapshots(configuration: .init(recording: recording))`.
    ///
    /// ```swift
    /// @Suite(.serialized, .snapshots(record: .missing))
    /// struct MySnapshotTests { }
    /// ```
    ///
    /// - Parameter recording: The recording mode to apply.
    /// - Returns: A modifier that sets the snapshot recording mode.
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
