# Contributing to Sunset

Read the [code of conduct](CODE_OF_CONDUCT.md) before participating.
[Report security issues privately](SECURITY.md).
For other changes, [search existing issues](https://github.com/i098/Sunset/issues) and discuss large changes before starting.

## Build from a clean checkout

Use an Apple Silicon Mac running macOS 15 or later.
Follow [setup](setup.md) for prerequisites, then run these commands from the repository root:

```sh
make bootstrap
make test build
```

## Check the change

- For Blood logic, add a regression test in [src/sunset.blood](src/sunset.blood). For example, check both sides of midnight and the exact end of an overnight schedule.
- For SwiftUI changes, open the menu bar panel, try the changed control, close the panel and reopen it. Check that previews end and saved settings persist.
- For lighting changes, note your original settings, use a comfortable brightness and restore your settings afterward. Stop if the light flickers or causes discomfort.

Use synthetic input in tests. Never record what someone types.

## Submit a pull request

Work on a branch in your fork and target `main`.
Use `type(scope): imperative summary` for commits and PR titles, for example `fix(lighting): detect modifier keys`.
Keep the change focused, link the issue if there is one, and describe the old and new behavior.
Update [usage](docs/usage.md) or [setup](setup.md) if the steps change.
Report the checks you ran and any hardware checks you skipped.
Wait for the `macOS` CI job to pass before merging.
