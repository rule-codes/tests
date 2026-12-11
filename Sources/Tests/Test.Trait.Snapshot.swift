public import Dependency
extension Test.Trait {
    @frozen public struct Snapshot: Sendable {
        public let configuration: Test.Snapshot.Configuration

        public init(configuration: Test.Snapshot.Configuration) {
            self.configuration = configuration
        }

        public init(recording: Test.Snapshot.Recording) {
            self.init(configuration: .init(recording: recording))
        }
    }
}

extension Test.Trait.Snapshot: Dependency.Key {
    public typealias Value = Test.Trait.Snapshot?

    @inlinable
    public static var liveValue: Test.Trait.Snapshot? { nil }
}

extension Test.Trait.Collection {
    public var snapshotRecording: Test.Snapshot.Recording? {
        get { self[Test.Trait.Snapshot.self]?.recording }
        set {
            if let newValue {
                self[Test.Trait.Snapshot.self] = Test.Trait.Snapshot(recording: newValue)
            } else {
                self[Test.Trait.Snapshot.self] = nil
            }
        }
    }
}

extension Test.Trait.Snapshot {
    public var recording: Test.Snapshot.Recording {
        configuration.recording
    }
}
