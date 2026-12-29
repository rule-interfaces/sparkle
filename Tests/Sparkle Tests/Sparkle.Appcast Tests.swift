import IETF_RFC_3986
import Testing
import W3C_XML

@testable import Sparkle

@Suite struct `Sparkle.Appcast Tests` {
    func item(_ build: Swift.String, version: Version.Tools, date: Int64) throws -> Sparkle.Appcast.Item {
        Sparkle.Appcast.Item(
            title: "Version \(version)",
            version: version,
            build: build,
            date: Time.Instant(secondsSinceUnixEpoch: date),
            minimum: "27.0",
            notes: "<p>Fixes</p>",
            url: try IETF.RFC.`3986`.URI("https://example.com/App-\(version).zip"),
            signature: Sparkle.Signature(ed: "abc==", length: 1234)
        )
    }

    func appcast() throws -> Sparkle.Appcast {
        Sparkle.Appcast(title: "App", link: try IETF.RFC.`3986`.URI("https://example.com"))
    }

    @Test func `an appcast reads back as it was written`() throws {
        let written = try appcast().offering(item("1", version: .init(major: 1, minor: 0, patch: 0), date: 1_793_577_600))
            .offering(item("2", version: .init(major: 1, minor: 1, patch: 0), date: 1_793_664_000))
        let text = try written.text
        let read = try Sparkle.Appcast(parsing: text)
        #expect(read == written)
        #expect(text.contains("sparkle:edSignature=\"abc==\""))
        #expect(text.contains("<sparkle:version>2</sparkle:version>"))
    }

    @Test func `an offer of an offered build replaces it and comes first`() throws {
        let first = try item("1", version: .init(major: 1, minor: 0, patch: 0), date: 1)
        let second = try item("2", version: .init(major: 1, minor: 1, patch: 0), date: 2)
        let appcast = try appcast().offering(first).offering(second).offering(first)
        #expect(appcast.items.map(\.build) == ["1", "2"])
    }

    @Test func `builds and previous leave out the version being released`() throws {
        let one = Version.Tools(major: 1, minor: 0, patch: 0)
        let two = Version.Tools(major: 1, minor: 1, patch: 0)
        let appcast = try appcast().offering(item("1", version: one, date: 1)).offering(item("2", version: two, date: 2))
        #expect(appcast.builds(except: two) == ["1"])
        #expect(appcast.previous(except: two)?.build == "1")
        #expect(appcast.previous(except: one)?.build == "2")
    }

    @Test func `a signature reads from the output of sign_update`() {
        let signature = Sparkle.Signature(parsing: "sparkle:edSignature=\"xyz==\" length=\"99\"\n")
        #expect(signature == Sparkle.Signature(ed: "xyz==", length: 99))
        #expect(Sparkle.Signature(parsing: "error") == nil)
    }

    @Test func `text that is not an appcast is refused`() {
        #expect(throws: Sparkle.Appcast.Failure.self) { try Sparkle.Appcast(parsing: "<feed/>") }
    }

    @Test func `a channel without a title or a description reads them as empty`() throws {
        let read = try Sparkle.Appcast(parsing: "<rss><channel><link>https://example.com</link></channel></rss>")
        #expect(read.title.isEmpty)
        #expect(read.description.isEmpty)
    }

    @Test func `a channel without a link is refused`() {
        #expect(throws: Sparkle.Appcast.Failure.invalid("the channel has no link")) {
            try Sparkle.Appcast(parsing: "<rss><channel><title>App</title></channel></rss>")
        }
    }

    @Test func `an item with a bare signature and no title, date or minimum is read`() throws {
        let read = try Sparkle.Appcast(
            parsing: """
                <rss><channel><link>https://example.com</link><item>\
                <version>3</version><shortVersionString>1.2.0</shortVersionString>\
                <enclosure url="https://example.com/App.zip" edSignature="abc==" length="12"/>\
                </item></channel></rss>
                """
        )
        let item = try #require(read.items.first)
        #expect(item.signature == Sparkle.Signature(ed: "abc==", length: 12))
        #expect(item.title.isEmpty)
        #expect(item.minimum.isEmpty)
        #expect(item.date == Time.Instant(secondsSinceUnixEpoch: 0))
    }

    @Test func `a signature is written as sign_update prints it`() {
        #expect(Sparkle.Signature(ed: "xyz==", length: 99).description == "sparkle:edSignature=\"xyz==\" length=\"99\"")
    }

    @Test func `an appcast XML cannot hold is refused instead of written`() throws {
        let appcast = Sparkle.Appcast(title: "\u{1}", link: try IETF.RFC.`3986`.URI("https://example.com"))
        #expect(throws: W3C.XML.Encode.Error.character("\u{1}")) { try appcast.text }
    }
}
