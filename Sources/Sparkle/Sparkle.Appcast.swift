public import IETF_RFC_3986

extension Sparkle {
    /// An appcast: the channel of an app and the updates it offers, newest first.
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
    /// Offers an update. An item of the same build is replaced; the newest item comes first.
    public func offering(_ item: Item) -> Self {
        var copy = self
        copy.items.removeAll { $0.build == item.build }
        copy.items.insert(item, at: 0)
        return copy
    }

    /// The builds that are offered, except that of `version`.
    public func builds(except version: Version.Tools) -> [Swift.String] {
        items.filter { $0.version != version }.map(\.build)
    }

    /// The newest item that is not `version`.
    public func previous(except version: Version.Tools) -> Item? {
        items.first { $0.version != version }
    }
}
