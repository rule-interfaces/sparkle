# sparkle

Sparkle's appcast and update signing, for Swift

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/sparkle", branch: "main")`
- `.product(name: "Sparkle", package: "sparkle")`
- `.product(name: "Sparkle Release", package: "sparkle")`, which needs `traits: ["Release"]` on the `.package` line

## Products

- `Sparkle` (library)
- `Sparkle Release` (library)

## Traits

- `Release`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Sparkle

- `Sparkle` (enum)
- `Sparkle.Appcast` (struct)
- `Sparkle.Appcast.Failure` (enum)
- `Sparkle.Appcast.Item` (struct)
- `Sparkle.Signature` (struct)

### Sparkle_Release

- `Sparkle.Release` (struct)
