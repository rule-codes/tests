public import Cardinal

extension Test.Environment {
    /// The number of processors of the host.
    public struct Processors: Sendable, Hashable {
        /// Number of physical CPU cores.
        public var physical: Cardinal

        /// Number of logical CPU cores (includes hyperthreading).
        public var logical: Cardinal

        public init(physical: Cardinal, logical: Cardinal) {
            self.physical = physical
            self.logical = logical
        }
    }
}
