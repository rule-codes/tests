import Synchronization

extension Test {
    @frozen public enum Manifest {
    }
}

extension Test.Manifest {
    private static let _factoryNames = Mutex<[Swift.String]>([])

    public static var factoryNames: [Swift.String] {
        _factoryNames.withLock { $0 }
    }

    public static func register(_ name: Swift.String) {
        _factoryNames.withLock { names in
            names.append(name)
        }
    }

    public static func register(_ names: [Swift.String]) {
        _factoryNames.withLock { existing in
            existing.append(contentsOf: names)
        }
    }
}
