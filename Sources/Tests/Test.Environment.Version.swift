extension Test.Environment {
    /// The versions of the host's operating system and of the Swift compiler.
    public struct Version: Sendable, Hashable {
        /// OS version string (e.g., "Darwin 24.3.0").
        // swift-linter:disable:next raw concept
        // REASON: the host's description for a benchmark report, such as Darwin 24.3.0; looked at Version.Semantic and Version.Tools, which refuse the system's name in front.
        public var system: Swift.String

        /// Swift compiler version (compile-time detected range).
        // swift-linter:disable:next raw concept
        // REASON: the compile-time detected range of the Swift compiler as report text, not one version; looked at Version.Semantic and Version.Tools, which hold a single version.
        public var swift: Swift.String

        public init(
            // swift-linter:disable:next raw concept
            // REASON: the host's description for a benchmark report, such as Darwin 24.3.0; looked at Version.Semantic and Version.Tools, which refuse the system's name in front.
            system: Swift.String,
            // swift-linter:disable:next raw concept
            // REASON: the compile-time detected range of the Swift compiler as report text, not one version; looked at Version.Semantic and Version.Tools, which hold a single version.
            swift: Swift.String
        ) {
            self.system = system
            self.swift = swift
        }
    }
}
