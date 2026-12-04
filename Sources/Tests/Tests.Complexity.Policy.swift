public import Cardinal
public import Test

extension Tests.Complexity {
    /// Configurable thresholds for complexity classification.
    ///
    /// All numeric values in this struct are **provisional** — they are
    /// implementation heuristics for the prototype, not normative API
    /// constants. They must be validated against a calibration suite of
    /// synthetic workloads before standardization.
    public struct Policy: Sendable {
        /// Candidate complexity classes to fit against.
        ///
        /// Default excludes ``Test/Benchmark/Complexity/Class/squareRoot``
        /// and ``Test/Benchmark/Complexity/Class/exponential`` for robustness.
        public var candidates: [Test.Benchmark.Complexity.Class]

        /// The minimum number of size points, and the minimum ratio between
        /// the largest and the smallest input size.
        ///
        /// `points` must be at least 5 for Mann-Kendall monotonicity testing to
        /// reach statistical significance (α = 0.05) with perfectly
        /// monotonic data. Recommend 8+ for noisy real-world benchmarks.
        /// A `scale` of 100.0 means sizes must span at least 2 orders
        /// of magnitude (e.g., 100 to 10,000).
        public var minimum: (points: Cardinal, scale: Double)

        /// The minimum R² for the log-log regression to be considered valid,
        /// and for a discrete candidate to be considered viable.
        public var floor: (logLog: Double, candidate: Double)

        /// The R² gaps above which the winner has high and medium confidence.
        public var separation: (high: Double, medium: Double)

        /// Minimum exponent deviation before cross-validation fails.
        ///
        /// This is the **floor** of the tolerance. The actual tolerance
        /// applied is `max(this, 0.3 × |effectiveExponent|)`, so higher
        /// exponents tolerate proportionally more noise. For sublinear
        /// classes (logarithmic, √n) the floor dominates, keeping
        /// cross-validation tight enough to catch misclassifications.
        public var exponentConsistencyTolerance: Double

        /// Maximum coefficient of variation for constant-time detection.
        ///
        /// When durations show no monotonic trend and their CV across
        /// sizes is below this threshold, the data is classified as
        /// constant-time without relying on OLS. Set to 0 to disable.
        ///
        /// Confidence scales with CV relative to this threshold:
        /// - CV < threshold × 0.2 → high confidence
        /// - CV < threshold × 0.5 → medium confidence
        /// - CV < threshold → low confidence
        public var variation: Double

        public init(
            candidates: [Test.Benchmark.Complexity.Class],
            minimum: (points: Cardinal, scale: Double),
            floor: (logLog: Double, candidate: Double),
            separation: (high: Double, medium: Double),
            exponentConsistencyTolerance: Double,
            variation: Double
        ) {
            self.candidates = candidates
            self.minimum = minimum
            self.floor = floor
            self.separation = separation
            self.exponentConsistencyTolerance = exponentConsistencyTolerance
            self.variation = variation
        }
    }
}

extension Tests.Complexity.Policy {
    /// Default policy with provisional thresholds.
    ///
    /// These values are implementation heuristics pending calibration.
    public static var `default`: Self {
        Self(
            candidates: [
                .constant,
                .logarithmic,
                .linear,
                .linearithmic,
                .quadratic,
                .cubic,
            ],
            minimum: (points: 5, scale: 100.0),
            floor: (logLog: 0.80, candidate: 0.85),
            separation: (high: 0.03, medium: 0.01),
            exponentConsistencyTolerance: 0.2,
            variation: 0.10
        )
    }
}

extension Tests.Complexity.Policy {
    // swift-format-ignore
    @available(*, deprecated, message: "rewrite: init(candidates: $0, minimum: (points: Cardinal(UInt(clamping: $1)), scale: $2), floor: (logLog: $3, candidate: $4), separation: (high: $5, medium: $6), exponentConsistencyTolerance: $7, variation: $8)")
    public init(
        candidateClasses: [Test.Benchmark.Complexity.Class],
        minimumSizePoints: Int,
        minimumScaleRange: Double,
        logLogRSquaredFloor: Double,
        candidateRSquaredFloor: Double,
        highSeparationThreshold: Double,
        mediumSeparationThreshold: Double,
        exponentConsistencyTolerance: Double,
        constantCVThreshold: Double
    ) {
        self.init(
            candidates: candidateClasses,
            minimum: (points: Cardinal(UInt(clamping: minimumSizePoints)), scale: minimumScaleRange),
            floor: (logLog: logLogRSquaredFloor, candidate: candidateRSquaredFloor),
            separation: (high: highSeparationThreshold, medium: mediumSeparationThreshold),
            exponentConsistencyTolerance: exponentConsistencyTolerance,
            variation: constantCVThreshold
        )
    }

    @available(*, deprecated, renamed: "candidates")
    public var candidateClasses: [Test.Benchmark.Complexity.Class] {
        get { candidates }
        set { candidates = newValue }
    }

    @available(*, deprecated, message: "minimum.points is a Cardinal")
    public var minimumSizePoints: Int {
        get { Int(clamping: minimum.points) }
        set { minimum.points = Cardinal(UInt(clamping: newValue)) }
    }

    @available(*, deprecated, renamed: "minimum.scale")
    public var minimumScaleRange: Double {
        get { minimum.scale }
        set { minimum.scale = newValue }
    }

    @available(*, deprecated, renamed: "floor.logLog")
    public var logLogRSquaredFloor: Double {
        get { floor.logLog }
        set { floor.logLog = newValue }
    }

    @available(*, deprecated, renamed: "floor.candidate")
    public var candidateRSquaredFloor: Double {
        get { floor.candidate }
        set { floor.candidate = newValue }
    }

    @available(*, deprecated, renamed: "separation.high")
    public var highSeparationThreshold: Double {
        get { separation.high }
        set { separation.high = newValue }
    }

    @available(*, deprecated, renamed: "separation.medium")
    public var mediumSeparationThreshold: Double {
        get { separation.medium }
        set { separation.medium = newValue }
    }

    @available(*, deprecated, renamed: "variation")
    public var constantCVThreshold: Double {
        get { variation }
        set { variation = newValue }
    }
}
