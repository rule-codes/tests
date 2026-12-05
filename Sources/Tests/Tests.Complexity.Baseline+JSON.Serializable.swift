public import File_System
public import IO_Kernel
public import JSON
public import Thread_Pool

extension Tests.Complexity.Baseline: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        var pairs: [(Swift.String, JSON)] = []

        if let cls = value.complexity {
            pairs.append(("bestClass", .string(cls.rawValue)))
        } else {
            pairs.append(("bestClass", .null))
        }

        pairs.append(("exponent", .number(value.exponent)))
        pairs.append(("confidence", .string(value.confidence.rawValue)))

        if let r2 = value.rSquared {
            pairs.append(("bestRSquared", .number(r2)))
        } else {
            pairs.append(("bestRSquared", .null))
        }

        return .object(pairs)
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        let bestClass: Test.Benchmark.Complexity.Class? =
            if json.bestClass.isNull || !json.bestClass.isString {
                nil
            } else {
                Test.Benchmark.Complexity.Class(
                    rawValue: try Swift.String.deserialize(json.bestClass)
                )
            }

        guard let exponent = Double(json.exponent) else {
            throw .missingKey("exponent")
        }

        let confidence: Tests.Complexity.Confidence
        if json.confidence.isString {
            let str = try Swift.String.deserialize(json.confidence)
            confidence = Tests.Complexity.Confidence(rawValue: str) ?? .inconclusive
        } else {
            confidence = .inconclusive
        }

        let bestRSquared: Double?
        bestRSquared =
            if json.bestRSquared.isNull || !json.bestRSquared.isNumber {
                nil
            } else {
                Double(json.bestRSquared)
            }

        return Self(
            complexity: bestClass,
            exponent: exponent,
            confidence: confidence,
            rSquared: bestRSquared
        )
    }
}

extension Tests.Complexity.Baseline {

    /// Resolves the complexity baseline file path.
    ///
    /// Uses the same `.benchmarks/` root as performance baselines but
    /// nests under a `complexity/` subdirectory to avoid collision.
    ///
    /// ```
    /// .benchmarks/complexity/{key}.json
    /// ```
    public static func path(
        root: File.Path? = nil,
        key: Swift.String
    ) -> File.Path {
        let baseRoot = root ?? Tests.Baseline.Storage.root()
        return baseRoot / "complexity" / File.Path.Component(unchecked: "\(key).json")
    }

    /// Loads a stored complexity baseline, or `nil` if none exists.
    public static func load(at path: File.Path) -> Tests.Complexity.Baseline? {
        let file = File(path)
        guard file.stat.exists else { return nil }

        do {
            return try file.read.full { span in
                let bytes: [Byte] = span.withUnsafeBufferPointer { unsafe .init($0) }
                return try Tests.Complexity.Baseline(jsonBytes: bytes)
            }
        } catch {
            return nil
        }
    }

    /// Saves this baseline to disk. Creates parent directories as needed.
    public func save(
        to path: File.Path
    ) throws(Tests.Baseline.Storage.Error) {
        if let parent = path.parent {
            let dir = File.Directory(parent)
            if !dir.stat.exists {
                do throws(File.System.Create.Directory.Error) {
                    try dir.create.recursive()
                } catch {
                    throw Tests.Baseline.Storage.Error.directoryCreationFailed(
                        path: parent,
                        underlying: Swift.String(describing: error)
                    )
                }
            }
        }

        let content = json.serialize(layout: .indented)
        do throws(File.System.Write.Atomic.Error) {
            try File(path).write.atomic(content)
        } catch {
            throw Tests.Baseline.Storage.Error.writeFailed(
                path: path,
                underlying: Swift.String(describing: error)
            )
        }
    }

}

extension Tests.Complexity.Baseline {
    /// Loads a stored complexity baseline, or `nil` if none exists.
    ///
    /// Async variant - runs blocking I/O on a dedicated thread pool.
    public static func load(
        at path: File.Path
    ) async throws(Kernel.Thread.Pool.Error) -> Tests.Complexity.Baseline? {
        let path = path
        let run:
            (
                Swift.Duration?, sending @escaping () -> Tests.Complexity.Baseline?
            ) async throws(Kernel.Thread.Pool.Error) -> sending Tests.Complexity.Baseline? = Kernel
                .Thread.Pool.shared.run
        return try await run(nil) {
            load(at: path)
        }
    }

    /// Saves this baseline to disk. Creates parent directories as needed.
    ///
    /// Async variant - runs blocking I/O on a dedicated thread pool.
    public func save(
        to path: File.Path
    ) async throws(Either<Kernel.Thread.Pool.Error, Tests.Baseline.Storage.Error>) {
        let baseline = self
        let path = path
        try await Kernel.Thread.Pool.shared.run { () throws(Tests.Baseline.Storage.Error) in
            try baseline.save(to: path)
        }
    }
}
