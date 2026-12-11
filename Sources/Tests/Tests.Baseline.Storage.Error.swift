public import File_System

extension Tests.Baseline.Storage {
    @frozen public enum Error: Swift.Error, Sendable {
        case readFailed(path: File.Path, underlying: Swift.String)

        case writeFailed(path: File.Path, underlying: Swift.String)

        case directoryCreationFailed(path: File.Path, underlying: Swift.String)

        case baselineMissing(path: File.Path)
    }
}

extension Tests.Baseline.Storage.Error: CustomStringConvertible {
    public var description: Swift.String {
        switch self {
        case .readFailed(let path, let underlying):
            return "Failed to read baseline at '\(path)': \(underlying)"

        case .writeFailed(let path, let underlying):
            return "Failed to write baseline to '\(path)': \(underlying)"

        case .directoryCreationFailed(let path, let underlying):
            return "Failed to create baseline directory '\(path)': \(underlying)"

        case .baselineMissing(let path):
            return "No baseline exists at '\(path)' and recording mode is 'never'"
        }
    }
}
