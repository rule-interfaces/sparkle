#if Release
    import Path
    public import Process
    public import Process_Interface
    public import Release_App
    import IETF_RFC_3986
    public import Sparkle

    extension Sparkle {
        /// The answer to the feed contract of `release`, over Sparkle's `sign_update`.
        public struct Release: Sendable {
            public let running: Process.Running

            /// The `sign_update` tool of Sparkle.
            public let tool: Swift.String

            public init(running: Process.Running, tool: Swift.String = "sign_update") {
                self.running = running
                self.tool = tool
            }
        }
    }

    extension Sparkle.Release {
        /// The contract, answered.
        public var feed: Release_App.Release.App.Feed {
            .init(
                ready: { _ in self.ready() },
                builds: { input in (try? Sparkle.Appcast(parsing: input.feed))?.builds(except: input.version) ?? [] },
                previous: { input in
                    (try? Sparkle.Appcast(parsing: input.feed))?.previous(except: input.version).map {
                        Release_App.Release.App.Published(version: $0.version, build: $0.build)
                    }
                },
                offer: { input in self.offer(input.item, in: input.feed) },
                signature: { (input) throws(Release_App.Release.App.Failure) in try self.signature(of: input.update) },
                sign: { (input) throws(Release_App.Release.App.Failure) in try self.sign(input.feed) },
                upgrade: { input in Self.upgrade(installed: input.installed, offered: input.offered) }
            )
        }
    }

    extension Sparkle.Release {
        func ready() -> Swift.String? {
            guard run([tool, "--help"]).succeeded else { return "\(tool) is not installed; it comes with Sparkle" }
            return nil
        }

        func offer(_ item: Release_App.Release.App.Feed.Item, in feed: Swift.String?) -> Swift.String {
            guard let signature = Sparkle.Signature(parsing: item.signature), let url = try? IETF.RFC.`3986`.URI(item.url) else {
                return feed ?? ""
            }
            let offered = Sparkle.Appcast.Item(
                title: "Version \(item.version)",
                version: item.version,
                build: item.build,
                date: item.date,
                minimum: item.minimum,
                notes: item.notes,
                url: url,
                signature: signature
            )
            let appcast = feed.flatMap { try? Sparkle.Appcast(parsing: $0) }
            let link = (try? IETF.RFC.`3986`.URI(item.url)) ?? url
            return (appcast ?? Sparkle.Appcast(title: item.name, link: link)).offering(offered).text
        }

        func signature(of update: Path::Path) throws(Release_App.Release.App.Failure) -> Swift.String {
            let output = run([tool, update.string])
            guard output.succeeded, let signature = Sparkle.Signature(parsing: output.stdout) else {
                throw .init("\(tool) did not sign \(update.string): \(output.said)")
            }
            return signature.description
        }

        func sign(_ feed: Path::Path) throws(Release_App.Release.App.Failure) {
            let output = run([tool, feed.string])
            guard output.succeeded else { throw .init("\(tool) did not sign \(feed.string): \(output.said)") }
        }

        /// A test that proves the installed build is offered a newer one, with Sparkle's version comparison.
        static func upgrade(installed: Swift.String, offered: [Swift.String]) -> Swift.String {
            """
            import Testing

            @Suite struct `Upgrade Path Tests` {
                @Test func `the installed build is offered a newer build`() {
                    func parts(_ build: String) -> [Int] { build.split(separator: ".").map { Int($0) ?? 0 } }
                    func newer(_ lhs: String, than rhs: String) -> Bool { parts(lhs).lexicographicallyPrecedes(parts(rhs)) == false && lhs != rhs }
                    let installed = "\(installed)"
                    let offered: [String] = [\(offered.map { "\"\($0)\"" }.joined(separator: ", "))]
                    #expect(offered.contains { newer($0, than: installed) })
                }
            }

            """
        }

        private struct Result {
            let succeeded: Swift.Bool
            let stdout: Swift.String
            let said: Swift.String
        }

        private func run(_ arguments: [Swift.String]) -> Result {
            let configuration = Process.Spawn.Configuration(
                executable: "/usr/bin/env",
                arguments: arguments,
                stdout: .pipe,
                stderr: .pipe,
                directory: nil
            )
            do throws(Process.Error) {
                let output = try running(configuration)
                let stdout = Swift.String(decoding: output.stdout ?? [], as: UTF8.self)
                let stderr = Swift.String(decoding: output.stderr ?? [], as: UTF8.self)
                return .init(succeeded: output.status == .exited(code: 0), stdout: stdout, said: [stderr, stdout].filter { !$0.isEmpty }.joined(separator: "\n"))
            } catch {
                return .init(succeeded: false, stdout: "", said: "\(error)")
            }
        }
    }
#endif
