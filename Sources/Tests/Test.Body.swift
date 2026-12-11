public import Test

extension Test {
    @frozen public struct Body: Sendable {
        private let kind: Kind
    }
}

extension Test.Body {
    public static func sync<E: Swift.Error>(
        _ body: @escaping @Sendable () throws(E) -> Void
    ) -> Self {
        Self(
            kind: .sync({ () throws(Error) in
                do throws(E) {
                    try body()
                } catch {
                    if error is Test.Requirement.Failed {
                        throw Error.requirementFailed
                    }
                    throw Error.caught(
                        type: Swift.String(describing: type(of: error as any Swift.Error)),
                        description: Swift.String(describing: error)
                    )
                }
            })
        )
    }

    public static func `async`<E: Swift.Error>(
        _ body: @escaping @Sendable () async throws(E) -> Void
    ) -> Self {
        Self(
            kind: .async({ () async throws(Error) in
                do throws(E) {
                    try await body()
                } catch {
                    if error is Test.Requirement.Failed {
                        throw Error.requirementFailed
                    }
                    throw Error.caught(
                        type: Swift.String(describing: type(of: error as any Swift.Error)),
                        description: Swift.String(describing: error)
                    )
                }
            })
        )
    }

    public func run() async throws(Error) {
        switch kind {
        case .sync(let body):
            try body()

        case .async(let body):
            try await body()
        }
    }

    public var isSync: Bool {
        if case .sync = kind { return true }
        return false
    }

    public var isAsync: Bool {
        if case .async = kind { return true }
        return false
    }
}

extension Test.Body {
    @usableFromInline internal enum Kind: Sendable {
        case sync(@Sendable () throws(Test.Body.Error) -> Void)
        case `async`(@Sendable () async throws(Test.Body.Error) -> Void)
    }
}

extension Test.Body {
    @frozen public enum Error: Swift.Error, Sendable {
        case caught(type: Swift.String, description: Swift.String)

        case requirementFailed
    }
}
