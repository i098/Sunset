# Set up Sunset

English · [العربية](docs/ar.md) · [简体中文](docs/zh-CN.md) · [Français](docs/fr.md) · [Русский](docs/ru.md) · [Español](docs/es.md)

Sunset controls the backlight on your Mac’s built-in keyboard.
Install the DMG or build the app from source using Terminal.
Only the guides are translated.
The app uses English.

## Check your Mac

Open **Apple menu > About This Mac** and check for an Apple silicon chip and macOS 15 or later.
If needed, update macOS in **System Settings > General > Software Update**.
Check that **Keyboard Brightness** in Control Center changes the light under the built-in keys.

## Install from the DMG

[Download Sunset-arm64.dmg](https://github.com/i098/Sunset/releases/latest/download/Sunset-arm64.dmg), open it and drag Sunset to Applications. Eject the disk image and open Sunset from Applications. No build tools are needed.

The app is ad hoc signed and not notarized. If macOS blocks it and you trust the download, follow [Apple’s first-launch instructions](https://support.apple.com/en-us/102445). Click the sunset in the menu bar to adjust the light.

## Install the build tools

Run `xcode-select -p` in Terminal.
If it prints a developer directory, skip the installation command.
Otherwise, run this command and finish the installation in the dialog:

```sh
xcode-select --install
```

The Xcode Command Line Tools include Git, Make, Clang and Swift.
Check that each prints a version and that the last command prints a macOS SDK path:

```sh
git --version
make --version
clang --version
swiftc --version
xcrun --show-sdk-path
```

## Build and install

Run each command in order.
Stop if a command fails.

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

`make bootstrap` downloads Blood 0.0.23 into `.build/blood` and verifies the download against a fixed checksum.
The version command should report `0.0.23`.
You do not need a global Blood installation.

`make test build` runs the tests and builds `Sunset.app` in the project folder.
`make install` installs the app in your account at `~/Applications/Sunset.app`.
Keep the project folder for updates.

## First launch

Click the sunset icon in the menu bar.
Sunset uses a count of key presses, not the characters you type.
You do not need to grant Accessibility or Input Monitoring access for this check.

Turn on the switch beside **Sunset**, select **Schedule** and turn off **Daily schedule**.
Set **When active** higher than **When idle**, then click **Done**.
Type a few words, then leave the keyboard and trackpad untouched for the interval shown under **Dim after**.
The keyboard should brighten as you type and dim after the delay.

## Update

Choose **Quit Sunset** in the menu bar panel.
**Done** only closes the panel.
For a DMG installation, repeat the [install steps](#install-from-the-dmg) and replace the existing copy. Your settings are kept.

For a source installation, return to the cloned `Sunset` folder in Terminal and run:

```sh
git pull --ff-only
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

## Uninstall

Turn off **Start at login**, then choose **Quit Sunset**.
Move `Sunset.app` from Applications to the Trash. For a source installation, use **Shift-Command-G** in Finder to open `~/Applications`.
The project folder and its local build tools are separate from the installed app.

[README](README.md) · [Using Sunset](docs/usage.md)
