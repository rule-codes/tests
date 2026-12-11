extension Tests.Complexity {
    @frozen public enum Reason: Swift.String, Sendable, Hashable, Codable {
        case insufficientData

        case insufficientScaleRange

        case nonMonotone

        case weakContinuousFit

        case noSeparatedWinner

        case inconsistentSignals
    }
}
