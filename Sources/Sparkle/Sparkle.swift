/// Sparkle's appcast: an RSS channel whose items carry the update's build, version,
/// minimum system version and the EdDSA signature of its archive.
public enum Sparkle {}

extension Sparkle {
    /// The namespace of Sparkle's own elements and attributes in an appcast.
    public static let namespace = "http://www.andymatuschak.org/xml-namespaces/sparkle"
}
