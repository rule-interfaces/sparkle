public import IETF_RFC_3986
import Product_Macro

extension Sparkle.Appcast {
    @Memberwise
    public struct Item: Sendable, Hashable {
        public let title: Swift.String

        public let version: Version.Tools

        public let build: Swift.String

        public let date: Time.Instant

        public let minimum: Swift.String

        @Default(nil)
        public let notes: Swift.String?

        public let url: IETF.RFC.`3986`.URI

        public let signature: Sparkle.Signature
    }
}
