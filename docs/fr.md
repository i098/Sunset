# Prise en main de Sunset

[English](../setup.md) · [العربية](ar.md) · [简体中文](zh-CN.md) · Français · [Русский](ru.md) · [Español](es.md)

Il vous faut un Mac avec puce Apple, clavier rétroéclairé intégré et macOS 15 ou ultérieur.
[Téléchargez le DMG](https://github.com/i098/Sunset/releases/latest) et faites glisser Sunset dans Applications, ou suivez les étapes de compilation ci-dessous.
Seuls les guides sont traduits.
L’interface reste en anglais.

Dans Terminal, vérifiez si les outils en ligne de commande de Xcode sont installés :

```sh
xcode-select -p
```

Si aucun chemin ne s’affiche, exécutez `xcode-select --install`, terminez l’installation et refaites la vérification.
`make bootstrap` télécharge Blood 0.0.23, vérifie la somme de contrôle prévue et installe les outils dans `.build/blood`, sans installation globale.
Vérifiez que la version affichée est `0.0.23` avant de lancer les tests, la compilation et l’installation.

```sh
git clone https://github.com/i098/Sunset.git
cd Sunset
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

Cliquez sur le soleil couchant dans la barre des menus.
Activez l’interrupteur à côté de **Sunset**, ouvrez **Schedule** et désactivez **Daily schedule**.
Réglez **When active** sur une valeur supérieure à **When idle**, puis cliquez sur **Done**.
Le clavier s’éclaire quand vous tapez.
Sans toucher au clavier ni au trackpad, attendez le délai **Dim after** pour voir la luminosité baisser.

Pour mettre à jour Sunset, choisissez **Quit Sunset**, puis exécutez ces commandes dans le dossier source `Sunset` :

```sh
git pull --ff-only
make bootstrap
.build/blood/bin/blood --version
make test build
make install
open ~/Applications/Sunset.app
```

Pour désinstaller l’application, choisissez **Quit Sunset**, puis placez `~/Applications/Sunset.app` dans la corbeille depuis le Finder.

[README](../README.md) · [Utilisation](usage.md)
