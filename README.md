# archtrail Homebrew tap

[archtrail](https://github.com/archtrail/archtrail) for macOS and Linux, with Node.js inside: nothing else needed.

```sh
brew install archtrail/tap/archtrail
archtrail --version
```

Mermaid, D2, Structurizr and draw.io diagrams need nothing else. To render PlantUML on your machine, also `brew install plantuml` and point archtrail at its jar:

```sh
export PLANTUML_JAR="$(brew --prefix plantuml)/libexec/plantuml.jar"
```

or use a Kroki server you run ([rendering guide](https://archtrail.github.io/archtrail/p/guides-rendering.html)).

## How the formula is kept current

`Formula/archtrail.rb` is written by [`scripts/update.sh`](scripts/update.sh) from the `SHA256SUMS` of an archtrail release. The [Update](.github/workflows/update.yml) workflow runs it every six hours, tests the new formula and commits it. Run it by hand from the Actions tab to package a release right away.
