import Environment
public import File_System
import IO_Kernel
import JSON
public import Thread

extension Tests.History {
    @frozen public enum Storage {}
}

extension Tests.History.Storage {
    public static func path(
        root: File.Path,
        testID: Test.ID,
        fingerprint: Swift.String
    ) -> File.Path {
        var result = root / File.Path.Component(unchecked: "\(testID.module)")

        if let suite = testID.suite {
            for component in suite.split(separator: ".") {
                // swiftlint:disable:next shorthand_operator
                result = result / File.Path.Component(unchecked: "\(component)")
            }
        }

        return result / File.Path.Component(unchecked: "\(testID.name)") / File.Path.Component(unchecked: "\(fingerprint).jsonl")
    }

}

extension Tests.History.Storage {
    public static var isEnabled: Bool {
        guard let value = Environment.read("SWIFT_BENCHMARK_HISTORY") else {
            return true
        }
        return value.lowercased() != "false"
    }

    public static var maxRecords: Int? {
        guard let value = Environment.read("SWIFT_BENCHMARK_HISTORY_MAX"),
            let max = Int(value), max > 0
        else { return nil }
        return max
    }
}

extension Tests.History.Storage {
    public static func append(
        _ record: Tests.History.Record,
        root: File.Path
    ) throws(Error) {
        let filePath = path(
            root: root,
            testID: record.testID,
            fingerprint: record.environment.fingerprint
        )

        if let parent = filePath.parent {
            try _ensureDirectory(at: parent)
        }

        let json = Tests.History.Record.serialize(record)
        let bytes = json.serialize(layout: .compacted, as: [UInt8].self)
        let line = Swift.String(decoding: bytes, as: UTF8.self) + "\n"

        do throws(File.System.Write.Append.Error) {
            try File(filePath).write.append(line)
        } catch {
            throw .writeFailed(
                path: filePath,
                underlying: Swift.String(describing: error)
            )
        }

        if let max = maxRecords {
            _pruneIfNeeded(at: filePath, max: max)
        }
    }

    private static func _ensureDirectory(
        at path: File.Path
    ) throws(Error) {
        let dir = File.Directory(path)
        if dir.stat.exists { return }

        do throws(File.System.Create.Directory.Error) {
            try dir.create.recursive()
        } catch {
            throw .directoryCreationFailed(
                path: path,
                underlying: Swift.String(describing: error)
            )
        }
    }

    private static func _pruneIfNeeded(at path: File.Path, max: Int) {
        let records = load(at: path)
        guard records.count > max else { return }

        let sorted = records.sorted { $0.timestamp < $1.timestamp }
        let kept = [Tests.History.Record](sorted.suffix(max))

        var lines: [Swift.String] = []
        for record in kept {
            let json = Tests.History.Record.serialize(record)
            let bytes = json.serialize(layout: .compacted, as: [UInt8].self)
            lines.append(Swift.String(decoding: bytes, as: UTF8.self))
        }
        let content = lines.joined(separator: "\n") + "\n"
        do throws(File.System.Write.Atomic.Error) {
            try File(path).write.atomic(content)
        } catch {
        }
    }
}

extension Tests.History.Storage {
    public static func append(
        _ record: Tests.History.Record,
        root: File.Path
    ) async throws(Either<Thread.Pool.Error, Tests.History.Storage.Error>) {
        let record = record
        let root = root
        try await Thread.Pool.shared.run { () throws(Error) in
            try append(record, root: root)
        }
    }
}

extension Tests.History.Storage {
    public static func load(at path: File.Path) -> [Tests.History.Record] {
        let file = File(path)
        guard file.stat.exists else { return [] }

        do throws(Either<File.System.Read.Full.Error, Never>) {
            return try file.read.full { span in
                let content = span.withUnsafeBufferPointer {
                    unsafe Swift.String(decoding: $0, as: UTF8.self)
                }
                return _parseJSONL(content)
            }
        } catch {
            return []
        }
    }

    public static func load(
        root: File.Path,
        testID: Test.ID,
        fingerprint: Swift.String
    ) -> [Tests.History.Record] {
        load(at: path(root: root, testID: testID, fingerprint: fingerprint))
    }

    private static func _parseJSONL(_ content: Swift.String) -> [Tests.History.Record] {
        var records: [Tests.History.Record] = []
        for line in content.split(separator: "\n", omittingEmptySubsequences: true) {
            let record: Tests.History.Record
            do throws(JSON.Error) {
                let json = try JSON.parse(Swift.String(line))
                record = try Tests.History.Record.deserialize(json)
            } catch {
                continue
            }
            records.append(record)
        }
        return records
    }
}

extension Tests.History.Storage {
    public static func load(
        at path: File.Path
    ) async throws(Thread.Pool.Error) -> [Tests.History.Record] {
        let path = path
        let run:
            (
                Swift.Duration?, sending @escaping () -> [Tests.History.Record]
            ) async throws(Thread.Pool.Error) -> sending [Tests.History.Record] = Thread
                .Pool.shared.run
        return try await run(nil) {
            load(at: path)
        }
    }

    public static func load(
        root: File.Path,
        testID: Test.ID,
        fingerprint: Swift.String
    ) async throws(Thread.Pool.Error) -> [Tests.History.Record] {
        let filePath = path(root: root, testID: testID, fingerprint: fingerprint)
        let run:
            (
                Swift.Duration?, sending @escaping () -> [Tests.History.Record]
            ) async throws(Thread.Pool.Error) -> sending [Tests.History.Record] = Thread
                .Pool.shared.run
        return try await run(nil) {
            load(at: filePath)
        }
    }
}
