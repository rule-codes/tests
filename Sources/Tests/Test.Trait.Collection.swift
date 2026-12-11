public import Dependency
extension Test.Trait {
    @frozen public struct Collection: Sendable {
        public var storage: Dependency.Values

        public init() {
            self.storage = .init()
        }

        public init(from traits: [Test.Trait]) {
            self.storage = .init()
            for trait in traits {
                switch trait.kind {
                case .timeLimit(let duration):
                    storage[Timeout.self] = duration

                case .tag(let name):
                    var tags = storage[Tag.self]
                    tags.insert(name)
                    storage[Tag.self] = tags

                case .enabled(let flag, let comment):
                    storage[Enabled.self] = Enabled(isEnabled: flag, comment: comment)

                case .bug(let id, let comment):
                    storage[Bug.self] = Bug(id: id, comment: comment)

                case .serialized:
                    storage[Serialized.self] = true

                case .exclusive(let group):
                    storage[Exclusive.self] = Exclusive(group: group)

                case .timed(let config):
                    storage[Timed.self] = config
                }
            }
        }

        public init(modifiers: [Modifier]) {
            self.storage = .init()
            for modifier in modifiers {
                modifier.apply(to: &self)
            }
        }
    }
}

extension Test.Trait.Collection {
    public subscript<K: Dependency.Key>(key: K.Type) -> K.Value
    where K.Value: Copyable, K.Value: Escapable {
        get { storage[key] }
        set { storage[key] = newValue }
    }
}
