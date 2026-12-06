import HTML_Render
import Testing
import Tests_Test_Support

extension Test::Test.Snapshot.Strategy
where Value: WHATWG.HTML.Document.`Protocol`, Format == Swift.String {
    static var html: Self {
        .html()
    }

    static func html(configuration: WHATWG.HTML.Context.Configuration = .pretty) -> Self {
        Test::Test.Snapshot.Strategy(
            pathExtension: "html",
            diffing: Test::Test.Snapshot.Diffing.lines,
            snapshot: { value in
                WHATWG.HTML.Context.Configuration.$current.withValue(configuration) {
                    do throws(WHATWG.HTML.Context.Configuration.Error) {
                        return try Swift.String(value, configuration: configuration)
                    } catch {
                        Issue.record("HTML rendering failed: \(error)")
                        return "HTML rendering failed: \(error)"
                    }
                }
            }
        )
    }
}

extension Test::Test.Snapshot.Strategy where Value: WHATWG.HTML.View, Format == Swift.String {
    static var html: Self {
        .html()
    }

    static func html(configuration: WHATWG.HTML.Context.Configuration = .pretty) -> Self {
        Test::Test.Snapshot.Strategy(
            pathExtension: "html",
            diffing: Test::Test.Snapshot.Diffing.lines,
            snapshot: { value in
                WHATWG.HTML.Context.Configuration.$current.withValue(configuration) {
                    do throws(WHATWG.HTML.Context.Configuration.Error) {
                        return try Swift.String(value, configuration: configuration)
                    } catch {
                        Issue.record("HTML rendering failed: \(error)")
                        return "HTML rendering failed: \(error)"
                    }
                }
            }
        )
    }
}
