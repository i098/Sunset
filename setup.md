# Set up Sunset

English · [العربية](docs/ar.md) · [简体中文](docs/zh-CN.md) · [Français](docs/fr.md) · [Русский](docs/ru.md) · [Español](docs/es.md)

Sunset controls the backlight on your Mac’s built-in keyboard.
There are no binary releases.
Build the app from source using Terminal.
Only the guides are translated.
The app uses English.

## Check your Mac

Open **Apple menu > About This Mac** and check for an Apple silicon chip and macOS 15 or later.
If needed, update macOS in **System Settings > General > Software Update**.
Check that **Keyboard Brightness** in Control Center changes the light under the built-in keys.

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
In Terminal, return to the cloned `Sunset` folder and run:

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
In Finder, press **Shift-Command-G**, enter `~/Applications`, then move `Sunset.app` to the Trash.
The project folder and its local build tools are separate from the installed app.

[README](README.md) · [Using Sunset](docs/usage.md)
