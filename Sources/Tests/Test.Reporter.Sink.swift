public import Test

extension Test.Reporter {
    @frozen public struct Sink: ~Copyable, Sendable {
        private let _send: @Sendable (Test.Event) async -> Void
        private let _finish: @Sendable () async -> Void

        public init(_ impl: some Implementation) {
            self._send = { event in await impl.send(event) }
            self._finish = { await impl.finish() }
        }

        private init(
            send: @escaping @Sendable (Test.Event) async -> Void,
            finish: @escaping @Sendable () async -> Void
        ) {
            self._send = send
            self._finish = finish
        }
    }
}

extension Test.Reporter.Sink {
    public func send(_ event: Test.Event) async {
        await _send(event)
    }

    public consuming func finish() async {
        await _finish()
    }

    public static func tee(
        _ first: consuming Self,
        _ second: consuming Self
    ) -> Self {
        let sendA = first._send
        let sendB = second._send
        let finishA = first._finish
        let finishB = second._finish
        return Self(
            send: { event in
                await sendA(event)
                await sendB(event)
            },
            finish: {
                await finishA()
                await finishB()
            }
        )
    }

    public var sender: Sender {
        Sender(_send: _send)
    }

    @frozen public struct Sender: Sendable {
        private let _send: @Sendable (Test.Event) async -> Void

        fileprivate init(_send: @escaping @Sendable (Test.Event) async -> Void) {
            self._send = _send
        }
    }
}

extension Test.Reporter.Sink.Sender {
    public func send(_ event: Test.Event) async {
        await _send(event)
    }
}
