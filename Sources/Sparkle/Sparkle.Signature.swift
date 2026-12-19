public import Cardinal

extension Sparkle {
    public struct Signature: Sendable, Hashable {
        public let ed: Swift.String

        public let length: Cardinal

        public init(ed: Swift.String, length: Cardinal) {
            self.ed = ed
            self.length = length
        }
    }
}

extension Sparkle.Signature: CustomStringConvertible {
    public var description: Swift.String {
        "sparkle:edSignature=\"\(ed)\" length=\"\(length)\""
    }
}

extension Sparkle.Signature {
    public init?(parsing text: Swift.String) {
        guard let signature = Self.value("sparkle:edSignature", in: text),
            let length = Self.value("length", in: text).flatMap({ UInt($0) }).map(Cardinal.init)
        else { return nil }
        self.init(ed: signature, length: length)
    }

    private static func value(_ name: Swift.String, in text: Swift.String) -> Swift.String? {
        guard let start = text.firstRange(of: "\(name)=\"") else { return nil }
        let rest = text[start.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        let value = Swift.String(rest[..<end])
        return value.isEmpty ? nil : value
    }
}
