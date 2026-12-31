# Быстрый старт с Sunset

[English](../setup.md) · [العربية](ar.md) · [简体中文](zh-CN.md) · [Français](fr.md) · Русский · [Español](es.md)

Нужен Mac с чипом Apple, встроенной клавиатурой с подсветкой и macOS 15 или новее.
[Скачайте DMG](https://github.com/i098/Sunset/releases/latest) и перетащите Sunset в папку «Программы» или соберите приложение из исходного кода по инструкции ниже.
Переведены только руководства.
Интерфейс приложения на английском языке.

В Терминале проверьте, установлены ли инструменты командной строки Xcode:

```sh
xcode-select -p
```

Если путь не появился, выполните `xcode-select --install`, завершите установку и повторите проверку.
Команда `make bootstrap` скачает Blood 0.0.23, сверит контрольную сумму с заданной и установит инструменты в `.build/blood`.
Глобальная установка не нужна.
Перед запуском тестов, сборкой и установкой приложения убедитесь, что команда проверки версии выводит `0.0.23`.

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

Нажмите значок заката в строке меню.
Включите переключатель рядом с **Sunset**, откройте **Schedule** и отключите **Daily schedule**.
Задайте для **When active** значение выше, чем для **When idle**, и нажмите **Done**.
При наборе текста подсветка станет ярче.
Если не трогать клавиатуру и трекпад в течение времени, указанного в **Dim after**, подсветка потускнеет.

Для обновления выберите **Quit Sunset** и выполните команды в папке `Sunset` с исходным кодом:

```sh
git pull --ff-only
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

Для удаления выберите **Quit Sunset** и переместите `~/Applications/Sunset.app` в Корзину через Finder.

[README](../README.md) · [Руководство пользователя](usage.md)
