public import Dependency
public import File_System
internal import ISO_9899_String
internal import Kernel
import Standard_Library_Extensions
public import Test

extension Test.Snapshot {
    @frozen public struct Configuration: Sendable {
        public var recording: Recording

        public var directory: File.Path?

        public var subdirectory: File.Path.Component?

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
    public static var `default`: Self {
        Self()
    }

    @frozen public enum Key: Dependency.Key {
    }

    public static var current: Self? {
        Dependency.Scope.current[Key.self]
    }
}

extension Test.Snapshot.Configuration.Key {
    public static var liveValue: Test.Snapshot.Configuration? { nil }
    public static var testValue: Test.Snapshot.Configuration? { nil }
}

extension Test.Snapshot.Configuration {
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
    public static func with<T, E: Swift.Error>(
        _ configuration: Configuration,
        operation: () throws(E) -> T
    ) throws(E) -> T {
        try Dependency.Scope.with(
            { $0[Configuration.Key.self] = configuration },
            operation: operation
        )
    }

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
