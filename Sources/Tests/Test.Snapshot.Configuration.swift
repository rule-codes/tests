public import Dependency
public import File_System
internal import ISO_9899_String
internal import Kernel
import Standard_Library_Extensions
public import Test

extension Test.Snapshot {
    /// Runtime configuration for snapshot testing.
    ///
    /// Configuration can be set at three levels (in precedence order):
    /// 1. Function parameter (highest priority)
    /// 2. Task-local via ``withConfiguration(_:operation:)``
    /// 3. Environment variable `SWIFT_SNAPSHOT_RECORD`
    /// 4. Default (``.missing``)
    ///
    /// ## Example
    ///
    /// ```swift
    /// // Set for a scope
    /// try Test.Snapshot.with(.init(recording: .all)) {
    ///     try expectSnapshot(of: output, as: .lines)
    /// }
    ///
    /// // Or via environment variable
    /// // SWIFT_SNAPSHOT_RECORD=all swift test
    /// ```
    public struct Configuration: Sendable {
        /// Default recording mode.
        public var recording: Recording

        /// Custom snapshot directory (nil = `.snapshots` relative to test file).
        public var directory: File.Path?

        /// Custom subdirectory name within the snapshot directory.
        ///
        /// Replaces the default file-stem-based grouping. Use this to group
        /// snapshots by suite name instead of by source file name.
        ///
        /// For example, setting `subdirectory: "PDF.Test.Snapshot"` produces:
        /// ```
        /// .snapshots/PDF.Test.Snapshot/<function>.<name>.<ext>
        /// ```
        /// instead of the default:
        /// ```
        /// .snapshots/Snapshot Tests/<function>.<name>.<ext>
        /// ```
        public var subdirectory: File.Path.Component?

        /// Creates a configuration.
        ///
        /// - Parameters:
        ///   - recording: The recording mode.
        ///   - directory: Custom directory for snapshots.
        ///   - subdirectory: Custom subdirectory name (nil = test file stem).
        public init(
            recording: Recording = .missing,
            directory: File.Path? = nil,
            subdirectory: File.Path.Component? = nil
        ) {
            self.recording = recording
            self.directory = directory
            self.subdirectory = subdirectory
        }
    }
}

extension Test.Snapshot.Configuration {
    /// Default configuration.
    ///
    /// Uses ``.missing`` recording mode and stores snapshots alongside tests.
    public static var `default`: Self {
        Self()
    }

    /// Dependency key for snapshot configuration.
    ///
    /// Provides optional configuration for each scope.
    public enum Key: Dependency.Key {
    }

    /// Current configuration for this scope.
    public static var current: Self? {
        Dependency.Scope.current[Key.self]
    }
}

extension Test.Snapshot.Configuration.Key {
    public static var liveValue: Test.Snapshot.Configuration? { nil }
    public static var testValue: Test.Snapshot.Configuration? { nil }
}

extension Test.Snapshot.Configuration {
    /// Resolves the effective recording mode.
    ///
    /// Checks (in order):
    /// 1. Explicit parameter
    /// 2. Task-local configuration
    /// 3. Environment variable `SWIFT_SNAPSHOT_RECORD`
    /// 4. Default (``.missing``)
    ///
    /// - Parameter recording: Explicitly provided recording mode, if any.
    /// - Returns: The resolved recording mode.
    public static func resolve(
        recording: Test.Snapshot.Recording?
    ) -> Test.Snapshot.Recording {
        if let recording { return recording }

        if let current = Self.current {
            return current.recording
        }

        if let env = unsafe Kernel.Environment.get("SWIFT_SNAPSHOT_RECORD"),
            let mode = Test.Snapshot.Recording(rawValue: Swift.String(env.view))
        {
            return mode
        }

        return .missing
    }
}

extension Test.Snapshot {
    /// Runs an operation with the given configuration.
    ///
    /// The configuration is available to all snapshot assertions within the operation.
    ///
    /// - Parameters:
    ///   - configuration: The configuration to use.
    ///   - operation: The operation to run.
    /// - Returns: The operation's result.
    public static func with<T, E: Swift.Error>(
        _ configuration: Configuration,
        operation: () throws(E) -> T
    ) throws(E) -> T {
        try Dependency.Scope.with(
            { $0[Configuration.Key.self] = configuration },
            operation: operation
        )
    }

    /// Runs an async operation with the given configuration.
    ///
    /// - Parameters:
    ///   - configuration: The configuration to use.
    ///   - operation: The async operation to run.
    /// - Returns: The operation's result.
    public static func with<T, E: Swift.Error>(
        _ configuration: Configuration,
        operation: () async throws(E) -> T
    ) async throws(E) -> T {
        try await Dependency.Scope.with(
            { $0[Configuration.Key.self] = configuration },
            operation: operation
        )
    }
}

extension Test.Snapshot.Configuration {
    @available(*, deprecated, renamed: "init(recording:directory:subdirectory:)")
    @_disfavoredOverload
    public init(
        recording: Test.Snapshot.Recording = .missing,
        snapshotDirectory: File.Path?,
        subdirectory: File.Path.Component? = nil
    ) {
        self.init(recording: recording, directory: snapshotDirectory, subdirectory: subdirectory)
    }

    @available(*, deprecated, renamed: "directory")
    public var snapshotDirectory: File.Path? {
        get { directory }
        set { directory = newValue }
    }
}

extension Test.Snapshot {
    @available(*, deprecated, renamed: "with(_:operation:)")
    public static func withConfiguration<T, E: Swift.Error>(
        _ configuration: Configuration,
        operation: () throws(E) -> T
    ) throws(E) -> T {
        try with(configuration, operation: operation)
    }

    @available(*, deprecated, renamed: "with(_:operation:)")
    public static func withConfiguration<T, E: Swift.Error>(
        _ configuration: Configuration,
        operation: () async throws(E) -> T
    ) async throws(E) -> T {
        try await with(configuration, operation: operation)
    }
}
