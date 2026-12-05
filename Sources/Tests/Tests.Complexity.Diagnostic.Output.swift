extension Tests.Complexity.Diagnostic {
    /// Whether an analysis prints its diagnostic to the console.
    public enum Output: Sendable, Hashable {
        /// The diagnostic is printed when the analysis ends.
        case printed

        /// The diagnostic is only returned.
        case unprinted
    }
}
