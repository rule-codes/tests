import File_System

extension Test {
    @frozen public struct Git: Sendable {
        public let sha: Swift.String?

        public let branch: Swift.String?

        public let dirty: Bool?
    }
}

extension Test.Git {
    public static func capture() -> Self {
        guard let head = _read(".git/HEAD") else {
            return Self(sha: nil, branch: nil, dirty: nil)
        }

        let refPrefix = "ref: "
        if head.hasPrefix(refPrefix) {
            let ref = Swift.String(head.dropFirst(refPrefix.count))
            let sha = _read(".git/\(ref)")
            let branchPrefix = "refs/heads/"
            let branch =
                ref.hasPrefix(branchPrefix)
                ? Swift.String(ref.dropFirst(branchPrefix.count))
                : nil
            return Self(sha: sha, branch: branch, dirty: nil)
        }

        return Self(sha: head, branch: nil, dirty: nil)
    }
}

private func _read(_ path: Swift.String) -> Swift.String? {
    let file = File(File.Path(stringLiteral: path))
    guard file.stat.exists else { return nil }
    let result: Swift.String
    do throws(Either<File.System.Read.Full.Error, Never>) {
        result = try file.read.full { span in
            span.withUnsafeBufferPointer { buffer in
                unsafe Swift.String(decoding: buffer, as: UTF8.self)
            }
        }
    } catch {
        return nil
    }

    var end = result.utf8.endIndex
    while end > result.utf8.startIndex {
        let before = result.utf8.index(before: end)
        let byte = result.utf8[before]
        guard byte == 0x0A || byte == 0x0D || byte == 0x20 || byte == 0x09 else { break }
        end = before
    }

    let trimmed = Swift.String(result[..<end])
    return trimmed.isEmpty ? nil : trimmed
}
