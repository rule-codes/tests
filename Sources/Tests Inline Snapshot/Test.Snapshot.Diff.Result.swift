#if SwiftSyntax
    import Test

    extension Test::Test.Snapshot.Diff.Result {
        /// Formats this diff result with a prefix message.
        func message(prefix: Swift.String) -> Swift.String {
            var result = prefix + "\n" + summary
            if let unifiedDiff {
                result += "\n\n\(unifiedDiff)"
            }
            return result
        }
    }
#endif
