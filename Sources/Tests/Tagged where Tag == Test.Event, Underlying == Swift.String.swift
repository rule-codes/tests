import Test

extension Tagged where Tag == Test.Event, Underlying == Swift.String {

    public static var plan: Self { Self(_unchecked: "planRecord") }

    public static var summary: Self { Self(_unchecked: "summaryRecord") }

    public static var performance: Self { Self(_unchecked: "performanceDiagnostic") }

    public static var complexity: Self { Self(_unchecked: "complexityDiagnostic") }

    public static var benchmarks: Self { Self(_unchecked: "performanceSummary") }
}
