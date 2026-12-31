# Inicio rápido de Sunset

[English](../setup.md) · [العربية](ar.md) · [简体中文](zh-CN.md) · [Français](fr.md) · [Русский](ru.md) · Español

Necesitas un Mac con chip de Apple, teclado retroiluminado integrado y macOS 15 o posterior.
[Descarga el DMG](https://github.com/i098/Sunset/releases/latest) y arrastra Sunset a Aplicaciones, o sigue los pasos para compilarlo desde el código fuente.
Solo se traducen las guías.
La interfaz está en inglés.

En Terminal, comprueba si tienes las herramientas de línea de comandos de Xcode:

```sh
xcode-select -p
```

Si no aparece una ruta, ejecuta `xcode-select --install`, completa la instalación y repite la comprobación.
`make bootstrap` descarga Blood 0.0.23, verifica la suma de comprobación prevista y lo instala en `.build/blood` sin necesidad de una instalación global.
Comprueba que la versión sea `0.0.23` antes de ejecutar las pruebas, compilar e instalar Sunset.

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

Haz clic en el icono de la puesta de sol en la barra de menús.
Activa el interruptor junto a **Sunset**, abre **Schedule** y desactiva **Daily schedule**.
Elige un valor más alto para **When active** que para **When idle** y pulsa **Done**.
El teclado se iluminará al escribir.
Deja de usar el teclado y el trackpad durante el intervalo de **Dim after** para ver cómo baja el brillo.

Para actualizar, elige **Quit Sunset** y ejecuta estos comandos en la carpeta `Sunset` que clonaste:

```sh
git pull --ff-only
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

Para desinstalar, elige **Quit Sunset** y mueve `~/Applications/Sunset.app` a la papelera desde el Finder.

[README](../README.md) · [Guía de uso](usage.md)
