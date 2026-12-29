#if Release
    import IETF_RFC_3986
    import Path
    import Process
    import Process_Interface
    import Release_App
    import Sparkle
    import Sparkle_Release
    import Testing

    @Suite
    struct `Sparkle.Release Tests` {
        static let update: Path::Path = "/tmp/Example.zip"

        static let appcast: Path::Path = "/tmp/appcast.xml"

        static let signed = "sparkle:edSignature=\"abc==\" length=\"12\""

        static func feed(exit: Swift.Int32 = 0, output: Swift.String = "") -> Release.App.Feed {
            Sparkle.Release(
                running: Process.Running { _ in
                    Process.Output(status: .exited(code: exit), stdout: Swift.Array(output.utf8), stderr: [])
                }
            ).feed
        }

        static func item(signature: Swift.String, name: Swift.String = "Example") throws -> Release.App.Feed.Item {
            Release.App.Feed.Item(
                name: name,
                version: Version.Tools(major: 1, minor: 1, patch: 0),
                build: "2",
                date: Time.Instant(secondsSinceUnixEpoch: 1_793_577_600),
                minimum: "27.0",
                notes: nil,
                url: try IETF.RFC.`3986`.URI("https://example.com/Example-1.1.0.zip"),
                signature: signature
            )
        }

        @Test
        func `the feed is ready when sign_update runs`() {
            #expect(Self.feed().ready() == nil)
            #expect(Self.feed(exit: 127).ready() == "sign_update is not installed; it comes with Sparkle")
        }

        @Test
        func `an offered item is read back as a build and as the previous release`() throws {
            let feed = Self.feed()
            let text = try feed.offer(try Self.item(signature: Self.signed), in: nil)
            let other = Version.Tools(major: 2, minor: 0, patch: 0)
            #expect(feed.builds(in: text, except: other) == ["2"])
            #expect(feed.previous(in: text, except: other)?.build == "2")
            #expect(feed.builds(in: "not a feed", except: other).isEmpty)
            #expect(feed.previous(in: "not a feed", except: other) == nil)
            #expect(try feed.offer(try Self.item(signature: Self.signed), in: text) == text)
        }

        @Test
        func `an item without a signature leaves the feed as it was`() throws {
            #expect(try Self.feed().offer(try Self.item(signature: "none"), in: "<rss/>") == "<rss/>")
            #expect(try Self.feed().offer(try Self.item(signature: "none"), in: nil).isEmpty)
        }

        @Test
        func `an appcast XML cannot hold is a release failure`() throws {
            #expect(throws: Release.App.Failure("the appcast could not be written: U+1 is not an XML character")) {
                try Self.feed().offer(try Self.item(signature: Self.signed, name: "\u{1}"), in: nil)
            }
        }

        @Test
        func `an update is signed with what sign_update prints`() throws {
            #expect(try Self.feed(output: Self.signed + "\n").signature(update: "/tmp/Example.zip") == Self.signed)
        }

        @Test
        func `a refused signature is a release failure with what was said`() {
            #expect(throws: Release.App.Failure("sign_update did not sign \(Self.update.string): no key")) {
                try Self.feed(exit: 1, output: "no key").signature(update: "/tmp/Example.zip")
            }
            #expect(throws: Release.App.Failure("sign_update did not sign \(Self.appcast.string): no key")) {
                try Self.feed(exit: 1, output: "no key").sign(feed: "/tmp/appcast.xml")
            }
        }

        @Test
        func `a refusal without any output says nothing more`() {
            let feed = Sparkle.Release(running: Process.Running { _ in Process.Output(status: .exited(code: 1), stdout: nil, stderr: nil) }).feed
            #expect(throws: Release.App.Failure("sign_update did not sign \(Self.appcast.string): ")) {
                try feed.sign(feed: "/tmp/appcast.xml")
            }
        }

        @Test
        func `a signed feed throws nothing`() {
            #expect(throws: Never.self) { try Self.feed().sign(feed: "/tmp/appcast.xml") }
        }

        @Test
        func `the upgrade test names the installed and the offered builds`() {
            let text = Self.feed().upgrade(installed: "1", offered: ["2", "3"])
            #expect(text.contains("let installed = \"1\""))
            #expect(text.contains("let offered: [String] = [\"2\", \"3\"]"))
        }
    }
#endif
