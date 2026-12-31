# Sunset

Sunset is a macOS menu bar app for Apple silicon MacBook users who want the built-in keyboard backlight to brighten on input and dim when idle.

[![macOS CI](https://github.com/i098/Sunset/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/i098/Sunset/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

## Install from source

Use macOS 15 or later with [Xcode Command Line Tools](setup.md#install-the-build-tools). There is no binary release.

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap && make test install
open ~/Applications/Sunset.app
```

[English](setup.md) · [العربية](docs/ar.md) · [简体中文](docs/zh-CN.md) · [Français](docs/fr.md) · [Русский](docs/ru.md) · [Español](docs/es.md)

<img src="docs/images/sunset.png" alt="Sunset panel with brightness controls, trackpad triggers and two draggable curves" width="340">

## Using Sunset

- **[Activity](docs/usage.md#activity):** Wake the backlight with typing, modifier keys, clicks or trackpad contact. Sunset does not record what you type.
- **[Fades](docs/usage.md#fades):** Adjust acceleration in each direction. Drag points to preview brightness on the keyboard.
- **[Schedule](docs/usage.md#schedule):** By default the keyboard lights from 6 PM to 7 AM. Disable the schedule for daytime use.
- **[Saved configurations](docs/usage.md#saved):** Switch between named settings, restore defaults or start at login.

Sunset uses private macOS interfaces that may change between OS versions. Quit the app before changing system backlight settings.

## Project map

[SwiftUI panel](Panel.swift) · [Configurations](Configurations.swift) · [Lighting controller](Lighting.swift) · [Curves](Curve.swift) · [Blood rules and tests](src/sunset.blood) · [Hardware bridge](Bridge.h) · [Touch input](Trackpad.c) · [CI](.github/workflows/ci.yml)

[Setup and updates](setup.md) · [Architecture](docs/architecture.md) · [Support](SUPPORT.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [History](docs/history.md) · [MIT license](LICENSE)
