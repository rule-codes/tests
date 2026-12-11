public import Cardinal
public import Test

extension Tests.Complexity {
    @frozen public struct Policy: Sendable {
        public var candidates: [Test.Benchmark.Complexity.Class]

        public var minimum: (points: Cardinal, scale: Double)

        public var floor: (logLog: Double, candidate: Double)

        public var separation: (high: Double, medium: Double)

        public var exponentConsistencyTolerance: Double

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

    @available(*, deprecated, message: "minimum.points is a Cardinal")
    public var minimumSizePoints: Int {
        get { Int(clamping: minimum.points) }
        set { minimum.points = Cardinal(UInt(clamping: newValue)) }
    }
}
