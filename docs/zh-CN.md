# Sunset 快速入门

[English](../setup.md) · [العربية](ar.md) · 简体中文 · [Français](fr.md) · [Русский](ru.md) · [Español](es.md)

需要配备 Apple 芯片和内置背光键盘的 Mac，系统版本为 macOS 15 或更高版本。
[下载 DMG](https://github.com/i098/Sunset/releases/latest)，将 Sunset 拖入“应用程序”文件夹，或按以下步骤从源代码构建。
只有指南提供译文，应用界面为英文。

在终端中检查是否已安装 Xcode 命令行工具：

```sh
xcode-select -p
```

如果没有显示开发者目录路径，请运行 `xcode-select --install`，等待安装完成后再检查一次。
`make bootstrap` 会下载 Blood 0.0.23，核对预设的校验和，并安装到 `.build/blood`，无需全局安装。
确认版本号为 `0.0.23` 后，再运行测试、构建并安装应用。

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

点按菜单栏中的日落图标，打开 **Sunset** 旁的开关，在 **Schedule** 中关闭 **Daily schedule**。
将 **When active** 设为高于 **When idle** 的亮度，然后点按 **Done**。
打字时键盘会变亮，停止使用键盘和触控板后，经过 **Dim after** 指定的时间，键盘会变暗。

更新前，选择 **Quit Sunset**，然后在终端中进入原来的 `Sunset` 项目目录，运行：

```sh
git pull --ff-only
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

如需卸载，请选择 **Quit Sunset**，然后在访达中将 `~/Applications/Sunset.app` 移到废纸篓。

[README](../README.md) · [使用指南](usage.md)
