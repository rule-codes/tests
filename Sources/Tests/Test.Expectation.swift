internal import Environment_Test
import Synchronization
public import Test

private let _expressionCounter = Atomic<UInt64>(0)
private let _expectationCounter = Atomic<UInt64>(0)

func _nextExpressionID() -> Test.Expression.ID {
    Test.Expression.ID(
        _unchecked: _expressionCounter.wrappingAdd(1, ordering: .relaxed).newValue
    )
}

func _nextExpectationID() -> Test.Expectation.ID {
    Test.Expectation.ID(
        _unchecked: _expectationCounter.wrappingAdd(1, ordering: .relaxed).newValue
    )
}

extension Test.Expectation {
    static func _reportExternalFailure(
        _ message: Swift.String,
        at location: Source.Location
    ) {
        guard Collector.current == nil else { return }
        Test.Issue(kind: .unconditional(Test.Text(message)), sourceLocation: location).report()
    }
}

extension Test.Expectation {
    public static func passing(
        sourceCode: Swift.String,
        at location: Source.Location
    ) -> Self {
        let expression = Test.Expression(
            id: _nextExpressionID(),
            code: sourceCode,
            sourceLocation: location
        )
        return Self(
            id: _nextExpectationID(),
            expression: expression,
            isPassing: true
        )
    }

    public static func failing(
        _ message: Swift.String,
        sourceCode: Swift.String,
        at location: Source.Location
    ) -> Self {
        let expression = Test.Expression(
            id: _nextExpressionID(),
            code: sourceCode,
            sourceLocation: location
        )
        return Self(
            id: _nextExpectationID(),
            expression: expression,
            isPassing: false,
            failure: Failure(message: Test.Text(message))
        )
    }

    @discardableResult
    public static func record(
        passing sourceCode: Swift.String,
        at location: Source.Location
    ) -> Self {
        let result = passing(sourceCode: sourceCode, at: location)
        Collector.current?.record(result)
        return result
    }

    @discardableResult
    public static func record(
        failing message: Swift.String,
        sourceCode: Swift.String,
        at location: Source.Location
    ) -> Self {
        let result = failing(message, sourceCode: sourceCode, at: location)
        Collector.current?.record(result)
        _reportExternalFailure(message, at: location)
        return result
    }
}
