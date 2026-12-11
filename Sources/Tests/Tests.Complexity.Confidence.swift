extension Tests.Complexity {
    @frozen public enum Confidence: Swift.String, Sendable, Hashable, Codable {
        case high

        case medium

        case low

        case inconclusive
    }
}

extension Tests.Complexity.Confidence {
    internal var order: Int {
        switch self {
        case .high: 3
        case .medium: 2
        case .low: 1
        case .inconclusive: 0
        }
    }
}
