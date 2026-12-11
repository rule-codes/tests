import Environment
public import File_System
import IO_Kernel
import JSON
public import Thread

extension Tests.Baseline {
    @frozen public enum Storage {}
}

extension Tests.Baseline.Storage {
    public static func root() -> File.Path {
        if let value = Environment.read("SWIFT_BENCHMARK_DIR"), !value.isEmpty {
            return File.Path(stringLiteral: value)
        }
        return File.Path(stringLiteral: ".benchmarks")
    }
}

extension Tests.Baseline.Storage {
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

        return result / File.Path.Component(unchecked: "\(testID.name)") / File.Path.Component(unchecked: "\(fingerprint).json")
    }

}

extension Tests.Baseline.Storage {
    public static func load(at path: File.Path) -> Test.Benchmark.Measurement? {
        let file = File(path)
        guard file.stat.exists else { return nil }

        do {
            return try file.read.full { span in
                let bytes: [Byte] = span.withUnsafeBufferPointer { unsafe .init($0) }
                let json = try JSON.parse(bytes)
                return try Test.Benchmark.Measurement(json: json)
            }
        } catch {
            return nil
        }
    }
}

extension Tests.Baseline.Storage {
    public static func load(
        at path: File.Path
    ) async throws(Thread.Pool.Error) -> Test.Benchmark.Measurement? {
        let path = path
        let run:
            (
                Swift.Duration?, sending @escaping () -> Test.Benchmark.Measurement?
            ) async throws(Thread.Pool.Error) -> sending Test.Benchmark.Measurement? = Thread
                .Pool.shared.run
        return try await run(nil) {
            load(at: path)
        }
    }
}

extension Tests.Baseline.Storage {
    public static func save(
        _ measurement: Test.Benchmark.Measurement,
        to path: File.Path
    ) throws(Self.Error) {
        if let parent = path.parent {
            try ensureDirectory(at: parent)
        }

        let content = measurement.json.serialize(layout: .indented)
        do throws(File.System.Write.Atomic.Error) {
            try File(path).write.atomic(content)
        } catch {
            throw Self.Error.writeFailed(
                path: path,
                underlying: Swift.String(describing: error)
            )
        }
    }

    public static func save(
        _ measurement: Test.Benchmark.Measurement,
        to path: File.Path
    ) async throws(Either<Thread.Pool.Error, Tests.Baseline.Storage.Error>) {
        let measurement = measurement
        let path = path
        try await Thread.Pool.shared.run { () throws(Self.Error) in
            try save(measurement, to: path)
        }
    }

    private static func ensureDirectory(
        at path: File.Path
    ) throws(Self.Error) {
        let dir = File.Directory(path)
        if dir.stat.exists { return }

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
