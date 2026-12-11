public import Cardinal
public import File_System
public import Test

extension Test.Snapshot {
    @frozen public enum Storage {}
}

extension Test.Snapshot.Storage {
    public static func path(
        // swift-linter:disable:next raw concept
        // REASON: the #filePath text of the test's call site, forwarded by callers that captured it; a leaf as Source.Location.filePath is, and File.Path refuses what a #filePath remapping or an empty location may hold.
        testFilePath: Swift.String,
        function: Swift.String,
        name: Swift.String?,
        counter: Cardinal,
        pathExtension: Swift.String,
        directory: File.Path? = nil,
        subdirectory: File.Path.Component? = nil
    ) -> File.Path {
        let testPath: File.Path = File.Path(stringLiteral: testFilePath)
        let testDir = testPath.parent ?? testPath

        var snapshotDir = directory ?? (testDir / ".snapshots")
        if let subdirectory {
            // swiftlint:disable:next shorthand_operator
            snapshotDir = snapshotDir / subdirectory
        }

        guard let name else {
            let cleanFunction = functionName(function)
            return snapshotDir / File.Path.Component(unchecked: "\(cleanFunction).\(counter).\(pathExtension)")
        }
        return snapshotDir / File.Path.Component(unchecked: "\(name).\(pathExtension)")
    }

    private static func functionName(_ function: Swift.String) -> Swift.String {
        if let parenIndex = function.firstIndex(of: "(") {
            return Swift.String(function[..<parenIndex])
        }
        return function
    }
}

extension Test.Snapshot.Storage {
    public static func reference(at path: File.Path) -> [Byte]? {
        let file = File(path)
        guard file.stat.exists else { return nil }

        do throws(Either<File.System.Read.Full.Error, Never>) {
            return try file.read.full { span in
                span.withUnsafeBufferPointer { unsafe Array($0) }
            }
        } catch {
            return nil
        }
    }

    public static func exists(at path: File.Path) -> Bool {
        File(path).stat.exists
    }
}

extension Test.Snapshot.Storage {
    public static func write(
        bytes: [Byte],
        to path: File.Path
    ) throws(Self.Error) {
        if let parent = path.parent {
            try ensure(directory: parent)
        }

        do throws(File.System.Write.Atomic.Error) {
            try File(path).write.atomic(contentsOf: bytes)
        } catch {
            throw Self.Error.writeFailed(
                path: path,
                underlying: Swift.String(describing: error)
            )
        }
    }

    public static func ensure(directory path: File.Path) throws(Self.Error) {
        let dir = File.Directory(path)

        if dir.stat.exists {
            return
        }

        do throws(File.System.Create.Directory.Error) {
            try dir.create.recursive()
        } catch {
            throw Self.Error.directoryCreationFailed(
                path: path,
                underlying: Swift.String(describing: error)
            )
        }
    }
}

extension Test.Snapshot.Storage {
    @frozen public enum Error: Swift.Error, Sendable {
        case readFailed(path: File.Path, underlying: Swift.String)

        case writeFailed(path: File.Path, underlying: Swift.String)

        case directoryCreationFailed(path: File.Path, underlying: Swift.String)
    }
}

extension Test.Snapshot.Storage.Error: CustomStringConvertible {
    public var description: Swift.String {
        switch self {
        case .readFailed(let path, let underlying):
            return "Failed to read snapshot at '\(path)': \(underlying)"

        case .writeFailed(let path, let underlying):
            return "Failed to write snapshot to '\(path)': \(underlying)"

        case .directoryCreationFailed(let path, let underlying):
            return "Failed to create snapshot directory '\(path)': \(underlying)"
        }
    }
}

extension Test.Snapshot.Storage {
    @available(*, deprecated, message: "counter: is a Cardinal, and snapshotDirectory: is directory:")
    @_disfavoredOverload
    public static func path<C: BinaryInteger>(
        // swift-linter:disable:next raw concept
        // REASON: the #filePath text of the test's call site, forwarded by callers that captured it; a leaf as Source.Location.filePath is, and File.Path refuses what a #filePath remapping or an empty location may hold.
        testFilePath: Swift.String,
        function: Swift.String,
        name: Swift.String?,
        counter: C,
        pathExtension: Swift.String,
        snapshotDirectory: File.Path? = nil,
        subdirectory: File.Path.Component? = nil
    ) -> File.Path {
        path(
            testFilePath: testFilePath,
            function: function,
            name: name,
            counter: Cardinal(UInt(clamping: counter)),
            pathExtension: pathExtension,
            directory: snapshotDirectory,
            subdirectory: subdirectory
        )
    }
}
