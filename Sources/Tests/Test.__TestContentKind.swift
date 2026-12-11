internal import ASCII

extension Test {
    @frozen public struct __TestContentKind: RawRepresentable, Equatable, Sendable {
        public let rawValue: UInt32

        public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }
    }
}

extension Test.__TestContentKind {
    private static func fourCC(
        _ a: UInt8,
        _ b: UInt8,
        _ c: UInt8,
        _ d: UInt8
    ) -> Self {
        Self(rawValue: UInt32(a) << 24 | UInt32(b) << 16 | UInt32(c) << 8 | UInt32(d))
    }

    public static let test = fourCC(
        ASCII.Character.Graphic.t,
        ASCII.Character.Graphic.e,
        ASCII.Character.Graphic.s,
        ASCII.Character.Graphic.t
    )

    public static let suite = fourCC(
        ASCII.Character.Graphic.s,
        ASCII.Character.Graphic.u,
        ASCII.Character.Graphic.i,
        ASCII.Character.Graphic.t
    )

    public static let exit = fourCC(
        ASCII.Character.Graphic.e,
        ASCII.Character.Graphic.x,
        ASCII.Character.Graphic.i,
        ASCII.Character.Graphic.t
    )
}
