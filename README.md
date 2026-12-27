![Homebrew  /  Moved · pass-the-crumbs](.github/readme.svg)

# Pass the Crumbs Homebrew Tap (retired)

**This tap is retired.** The [shared Homebrew tap](https://github.com/hongkongkiwi-ai-lab/homebrew-tap) now publishes [`pass-the-crumbs`](https://github.com/hongkongkiwi-ai-lab/homebrew-tap/blob/main/Formula/pass-the-crumbs.rb) for macOS and Linux.

## First installation

```sh
brew install hongkongkiwi-ai-lab/tap/pass-the-crumbs
crumbs --version
```

## Moving from this tap

Check `brew info pass-the-crumbs` first. Run the migration below only if your installed formula came from `hongkongkiwi-ai-lab/pass-the-crumbs`. Homebrew requires removing that copy before you can untap its source.

```sh
brew uninstall pass-the-crumbs
brew untap hongkongkiwi-ai-lab/pass-the-crumbs
brew install hongkongkiwi-ai-lab/tap/pass-the-crumbs
crumbs --version
```

If you only added the old tap, skip the uninstall step.

[Project documentation](https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs) · [All formulas](https://github.com/hongkongkiwi-ai-lab/homebrew-tap#formulas)
