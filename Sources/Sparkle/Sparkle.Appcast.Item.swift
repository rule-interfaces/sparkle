public import IETF_RFC_3986

extension Sparkle.Appcast {
    /// One update offered by an appcast.
    public struct Item: Sendable, Hashable {
        public let title: Swift.String

        /// `sparkle:shortVersionString`.
        public let version: Version.Tools

        /// `sparkle:version`, the build number Sparkle compares.
        public let build: Swift.String

        public let date: Time.Instant

        /// `sparkle:minimumSystemVersion`.
        public let minimum: Swift.String

        /// The release notes, as HTML in `description`.
        public let notes: Swift.String?

        public let url: IETF.RFC.`3986`.URI

        public let signature: Sparkle.Signature

        public init(
            title: Swift.String,
            version: Version.Tools,
            build: Swift.String,
            date: Time.Instant,
            minimum: Swift.String,
            notes: Swift.String? = nil,
            url: IETF.RFC.`3986`.URI,
            signature: Sparkle.Signature
        ) {
            self.title = title
            self.version = version
            self.build = build
            self.date = date
            self.minimum = minimum
            self.notes = notes
            self.url = url
            self.signature = signature
        }
    }
}
