extension Tests.Complexity.Diagnostic {
    @frozen public enum Output: Sendable, Hashable {
        case printed

        case unprinted
    }
}
