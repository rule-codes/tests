#if SwiftSyntax
    import Test

    extension Test::Test.Snapshot.Diff.Result {
        func message(prefix: Swift.String) -> Swift.String {
            var result = prefix + "\n" + summary
            if let unified {
                result += "\n\n\(unified)"
            }
            return result
        }
    }
#endif
