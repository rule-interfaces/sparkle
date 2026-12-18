extension Sparkle {
    /// The signature of an update archive, as Sparkle's `sign_update` prints it:
    /// `sparkle:edSignature="…" length="…"`.
    public struct Signature: Sendable, Hashable {
        public let edSignature: Swift.String

        public let length: Int

        public init(edSignature: Swift.String, length: Int) {
            self.edSignature = edSignature
            self.length = length
        }
    }
}

extension Sparkle.Signature: CustomStringConvertible {
    public var description: Swift.String {
        "sparkle:edSignature=\"\(edSignature)\" length=\"\(length)\""
    }
}

extension Sparkle.Signature {
    /// Reads the output of `sign_update`; nil when it names no signature or no length.
    public init?(parsing text: Swift.String) {
        guard let signature = Self.value("sparkle:edSignature", in: text),
            let length = Self.value("length", in: text).flatMap({ Int($0) })
        else { return nil }
        self.init(edSignature: signature, length: length)
    }

    private static func value(_ name: Swift.String, in text: Swift.String) -> Swift.String? {
        guard let start = text.firstRange(of: "\(name)=\"") else { return nil }
        let rest = text[start.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        let value = Swift.String(rest[..<end])
        return value.isEmpty ? nil : value
    }
}
