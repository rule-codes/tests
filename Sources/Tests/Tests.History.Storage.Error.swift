public import File_System

extension Tests.History.Storage {
    @frozen public enum Error: Swift.Error, Sendable {
        case writeFailed(path: File.Path, underlying: Swift.String)

        case directoryCreationFailed(path: File.Path, underlying: Swift.String)
    }
}
