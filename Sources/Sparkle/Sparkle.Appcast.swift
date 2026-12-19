public import IETF_RFC_3986

extension Sparkle {
    public struct Appcast: Sendable, Hashable {
        public let title: Swift.String

        public let link: IETF.RFC.`3986`.URI

        public let description: Swift.String

        public private(set) var items: [Item]

        public init(title: Swift.String, link: IETF.RFC.`3986`.URI, description: Swift.String = "", items: [Item] = []) {
            self.title = title
            self.link = link
            self.description = description
            self.items = items
        }
    }
}

extension Sparkle.Appcast {
    public func offering(_ item: Item) -> Self {
        var copy = self
        copy.items.removeAll { $0.build == item.build }
        copy.items.insert(item, at: 0)
        return copy
    }

    public func builds(except version: Version.Tools) -> [Swift.String] {
        items.filter { $0.version != version }.map(\.build)
    }

    public func previous(except version: Version.Tools) -> Item? {
        items.first { $0.version != version }
    }
}
