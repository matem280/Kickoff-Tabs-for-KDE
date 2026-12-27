# Kickoff Tabs for KDE Plasma 6

The classic tabbed Kickoff application launcher, back on Plasma 6: favorites, applications, computer, history and leave, one click apart along the bottom edge. It is based on the Kickoff code from Plasma 5.20, before the 5.21 redesign.

![Applications tab](screenshots/applications.png)

| Favorites | Search |
|---|---|
| ![Favorites tab](screenshots/favorites.png) | ![Search](screenshots/search.png) |

## Features

- Tabs for Favorites, Applications, Computer, History, Often Used and Leave; choose which ones are shown and drag them into any order
- Optional tab switching on hover
- Search as you type, with full keyboard navigation
- Reorder favorites by dragging them
- Adapts to panels on any screen edge
- Follows your Plasma style and color scheme, light or dark
- Available in 22 languages

## Requirements

KDE Plasma 6. Tested on Plasma 6.6, on both Wayland and X11. Touch input has not been tested.

## Install

```sh
git clone https://github.com/matem280/Kickoff-Tabs-for-KDE.git
cd Kickoff-Tabs-for-KDE
kpackagetool6 -t Plasma/Applet -i package
```

Then right-click your current launcher, choose **Show Alternatives…** and pick **Kickoff Tabs**.

To update, run `git pull`, then `kpackagetool6 -t Plasma/Applet -u package`, and log out and back in.

To remove it, run `kpackagetool6 -t Plasma/Applet -r studio.hassel.kickofftabs`.

## Translations

The translations are in `translate/`. Many of the strings come from the KDE translation teams; the rest have not all been reviewed by native speakers, so corrections are very welcome. To add a language, copy an existing `.po` file, translate it, and run `./build.sh`.

## Build

`./build.sh` compiles the translations and creates an installable `.plasmoid` file. It needs `gettext` and `zip`.

## Credits and license

The original Kickoff was written by Martin Gräßlin, Gregor Taetzner, Marco Martin, Sebastian Kügler, Eike Hein, Mikel Johnson, John Salatas and other KDE contributors; see the headers of the source files. Plasma 6 port by HASSEL Design Studio.

Licensed under [GPL-2.0-or-later](LICENSE). This is an independent project, not an official KDE release.
