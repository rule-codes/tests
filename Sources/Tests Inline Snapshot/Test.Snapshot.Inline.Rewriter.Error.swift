#if SwiftSyntax
    public import Test

    extension Test::Test.Snapshot.Inline.Rewriter {
        @frozen public enum Error: Swift.Error, Sendable {
            case readFailed(path: Swift.String, underlying: Swift.String)

            case writeFailed(path: Swift.String, underlying: Swift.String)

            case callSiteNotFound(path: Swift.String, line: Int, column: Int)
        }
    }
#endif
