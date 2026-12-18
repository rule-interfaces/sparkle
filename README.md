# sparkle

Sparkle's appcast as a typed document over [rss](https://github.com/rule-codes/rss), with the item fields and the signature of an update.

- `Sparkle`: `Sparkle.Appcast`, `Sparkle.Appcast.Item` and `Sparkle.Signature`. An appcast is written as RSS with Sparkle's elements and read back.
- `Sparkle Release` (trait `Release`): the answer to the feed contract of [release](https://github.com/rule-codes/release), `Release.App.Feed`, over Sparkle's `sign_update`.

Licence: AGPL 3.0 only; a commercial licence is sold at https://rule.codes.
