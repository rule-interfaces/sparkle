import IETF_RFC_3986
import Testing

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
            signature: Sparkle.Signature(edSignature: "abc==", length: 1234)
        )
    }

    func appcast() throws -> Sparkle.Appcast {
        Sparkle.Appcast(title: "App", link: try IETF.RFC.`3986`.URI("https://example.com"))
    }

    @Test func `an appcast reads back as it was written`() throws {
        let written = try appcast().offering(item("1", version: .init(major: 1, minor: 0, patch: 0), date: 1_793_577_600))
            .offering(item("2", version: .init(major: 1, minor: 1, patch: 0), date: 1_793_664_000))
        let read = try Sparkle.Appcast(parsing: written.text)
        #expect(read == written)
        #expect(written.text.contains("sparkle:edSignature=\"abc==\""))
        #expect(written.text.contains("<sparkle:version>2</sparkle:version>"))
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
        #expect(signature == Sparkle.Signature(edSignature: "xyz==", length: 99))
        #expect(Sparkle.Signature(parsing: "error") == nil)
    }

    @Test func `text that is not an appcast is refused`() {
        #expect(throws: Sparkle.Appcast.Failure.self) { try Sparkle.Appcast(parsing: "<feed/>") }
    }
}
