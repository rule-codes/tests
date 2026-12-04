import Test

extension Tagged where Tag == Test.Event, Underlying == Swift.String {

    /// Structured plan record with git, environment, and test list.
    public static var plan: Self { Self(_unchecked: "planRecord") }

    /// Structured summary record with counts and failures.
    public static var summary: Self { Self(_unchecked: "summaryRecord") }

    /// A single performance diagnostic from a `.timed()` test.
    public static var performance: Self { Self(_unchecked: "performanceDiagnostic") }

    /// A complexity analysis diagnostic.
    public static var complexity: Self { Self(_unchecked: "complexityDiagnostic") }

    /// Summary table across all performance tests in the run.
    public static var benchmarks: Self { Self(_unchecked: "performanceSummary") }
}

extension Tagged where Tag == Test.Event, Underlying == Swift.String {
    @available(*, deprecated, renamed: "plan")
    public static var planRecord: Self { plan }

    @available(*, deprecated, renamed: "summary")
    public static var summaryRecord: Self { summary }

    @available(*, deprecated, renamed: "performance")
    public static var performanceDiagnostic: Self { performance }

    @available(*, deprecated, renamed: "complexity")
    public static var complexityDiagnostic: Self { complexity }

    @available(*, deprecated, renamed: "benchmarks")
    public static var performanceSummary: Self { benchmarks }
}
