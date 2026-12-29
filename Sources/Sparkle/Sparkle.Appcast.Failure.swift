import Cardinal
import IETF_RFC_3986
import IETF_RFC_5322
public import RSS
import RSS_XML
public import W3C_XML

extension Sparkle.Appcast {
    public enum Failure: Swift.Error, Equatable {
        case notAnAppcast
        case invalid(Swift.String)
    }

    public var channel: RSS.Channel {
        RSS.Channel(
            title: title,
            link: link,
            description: description,
            items: items.compactMap { $0.rssItem }
        )
    }

    public var document: W3C.XML.Document {
        var channel = W3C.XML.Element(self.channel)
        var position = 0
        channel.content = channel.content.map { content in
            guard case .element(var element) = content, element.name.local == "item", position < items.count else { return content }
            defer { position += 1 }
            element.sparkle(items[position])
            return .element(element)
        }
        return W3C.XML.Document(
            declaration: W3C.XML.Declaration(version: .v1_0, encoding: "UTF-8"),
            root: W3C.XML.Element(
                name: "rss",
                attributes: [W3C.XML.Attribute(name: "version", value: "2.0")],
                content: [.element(channel)],
                namespaces: [W3C.XML.Namespace(prefix: "sparkle", uri: Sparkle.namespace)]
            )
        )
    }

    public var text: Swift.String {
        get throws(W3C.XML.Encode.Error) { Swift.String(decoding: try document.encode(), as: UTF8.self) + "\n" }
    }

    public init(parsing text: Swift.String) throws(Failure) {
        var body = Substring(text)
        if body.hasPrefix("<?xml"), let end = body.firstRange(of: "?>") { body = body[end.upperBound...] }
        let root: W3C.XML.Element
        do { root = try W3C.XML.fragment(Swift.String(body)) } catch { throw .invalid("\(error)") }
        guard root.name.local == "rss", let channel = root.child("channel") else { throw .notAnAppcast }
        guard let link = channel.child("link").flatMap({ Self.uri($0.textContent) }) else { throw .invalid("the channel has no link") }
        self.init(
            title: channel.child("title")?.textContent ?? "",
            link: link,
            description: channel.child("description")?.textContent ?? "",
            items: channel.children("item").compactMap(Item.init(element:))
        )
    }
}

extension Sparkle.Appcast {
    fileprivate static func uri(_ text: Swift.String) -> IETF.RFC.`3986`.URI? {
        do { return try IETF.RFC.`3986`.URI(text) } catch { return nil }
    }

    fileprivate static func seconds(_ text: Swift.String) -> Int64? {
        do { return try IETF.RFC.`5322`.DateTime(text).secondsSinceEpoch } catch { return nil }
    }
}

extension Sparkle.Appcast.Item {
    fileprivate var rssItem: RSS.Item? {
        do { return try RSS.Item(title: title, description: notes, enclosure: enclosure, pubDate: pubDate) } catch { return nil }
    }

    fileprivate var pubDate: IETF.RFC.`5322`.DateTime {
        IETF.RFC.`5322`.DateTime(secondsSinceEpoch: date.seconds)
    }

    fileprivate var enclosure: RSS.Enclosure {
        RSS.Enclosure(url: url, length: signature.length, type: "application/octet-stream")
    }

    fileprivate init?(element: W3C.XML.Element) {
        guard let build = element.child("version")?.textContent,
            let version = element.child("shortVersionString").flatMap({ Version.Tools(parsing: $0.textContent) }),
            let enclosure = element.child("enclosure"),
            let url = enclosure.attribute("url").flatMap({ Sparkle.Appcast.uri($0) }),
            let ed = enclosure.attribute("sparkle:edSignature") ?? enclosure.attribute("edSignature"),
            let length = enclosure.attribute("length").flatMap({ UInt($0).map(Cardinal.init) })
        else { return nil }
        let seconds = element.child("pubDate").flatMap { Sparkle.Appcast.seconds($0.textContent) }
        self.init(
            title: element.child("title")?.textContent ?? "",
            version: version,
            build: build,
            date: Time.Instant(secondsSinceUnixEpoch: seconds ?? 0),
            minimum: element.child("minimumSystemVersion")?.textContent ?? "",
            notes: element.child("description")?.textContent,
            url: url,
            signature: Sparkle.Signature(ed: ed, length: length)
        )
    }
}

extension W3C.XML.Element {
    fileprivate mutating func sparkle(_ item: Sparkle.Appcast.Item) {
        let added = { (name: W3C.XML.Name, text: Swift.String) in
            W3C.XML.Content.element(.init(name: name, content: [.text(text)]))
        }
        content += [
            added("sparkle:version", item.build),
            added("sparkle:shortVersionString", item.version.description),
            added("sparkle:minimumSystemVersion", item.minimum),
        ]
        content = content.map { content in
            guard case .element(var element) = content, element.name.local == "enclosure" else { return content }
            element.attributes.append(.init(name: "sparkle:edSignature", value: item.signature.ed))
            return .element(element)
        }
    }
}

extension Sparkle.Appcast.Failure: Swift.Hashable {}
