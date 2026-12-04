#if SwiftSyntax
    import File_System
    import Test

    extension Test::Test.Snapshot.Storage {
        /// Resolves a file-backed snapshot against the filesystem reference.
        ///
        /// Returns a failure message, or `nil` when the snapshot matches.
        static func resolve<Value, Format: Sendable>(
            actual: Format,
            strategy: Test::Test.Snapshot.Strategy<Value, Format>,
            name: Swift.String,
            mode: Test::Test.Snapshot.Recording,
            filePath: Swift.String,
            function: Swift.String,
            directory: File.Path? = nil,
            subdirectory: File.Path.Component? = nil
        ) -> Swift.String? {
            let snapshotPath = path(
                testFilePath: filePath,
                function: function,
                name: name,
                counter: 0,
                pathExtension: strategy.pathExtension ?? "",
                directory: directory,
                subdirectory: subdirectory
            )
            let actualBytes = strategy.diffing.toBytes(actual)
            let referenceBytes = reference(at: snapshotPath)
            let pathString = Swift.String("\(snapshotPath)")

            func write() -> Swift.String? {
                do throws(Self.Error) {
                    try Self.write(bytes: actualBytes, to: snapshotPath)
                    return nil
                } catch {
                    return "Failed to write snapshot: \(error)"
                }
            }

            func compare(_ reference: [Byte]) -> Swift.String? {
                if reference == actualBytes { return nil }

                guard let referenceFormat = strategy.diffing.fromBytes(reference) else {
                    return "Failed to deserialize reference snapshot at: \(pathString)"
                }

                if let diff = strategy.diffing.diff(referenceFormat, actual) {
                    Test::Test.Attachment.collector.record(
                        .init(
                            name: "actual.\(strategy.pathExtension ?? "bin")",
                            bytes: actualBytes
                        )
                    )
                    Test::Test.Attachment.collector.record(
                        .init(name: "snapshot-diff.txt", string: diff.description)
                    )
                    return diff.message(
                        prefix: "Snapshot does not match reference at: \(pathString)"
                    )
                }
                return nil
            }

            switch mode {
            case .all:
                return write()

            case .missing:
                if let referenceBytes { return compare(referenceBytes) }
                return write()

            case .never:
                if let referenceBytes { return compare(referenceBytes) }
                return "No reference snapshot at: \(pathString). "
                    + "Use record mode '.missing' or '.all'."

            case .failed:
                if let referenceBytes {
                    let failure = compare(referenceBytes)
                    if failure != nil { _ = write() }
                    return failure
                }
                return write()
            }
        }
    }
#endif
