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
- Available in 40 languages

## Requirements

KDE Plasma 6. Tested on Plasma 6.6, on both Wayland and X11. Touch input has not been tested.

## Install

```sh
git clone https://github.com/matem280/Kickoff-Tabs-for-KDE.git
cd Kickoff-Tabs-for-KDE
kpackagetool6 -t Plasma/Applet -i package
```

If `kpackagetool6` is missing on Ubuntu, Linux Mint or Debian, run `sudo apt install kpackagetool6` first.

Then right-click your current launcher, choose **Show Alternatives…** and pick **Kickoff Tabs**.

To update, run `git pull`, then `kpackagetool6 -t Plasma/Applet -u package`, and log out and back in.

To remove it, run `kpackagetool6 -t Plasma/Applet -r studio.hassel.kickofftabs`.

## Translations

The translations are in `translate/`. Many of the strings come from the KDE translation teams; the rest have not all been reviewed by native speakers, so corrections are very welcome. To add a language, copy an existing `.po` file, translate it, and run `./build.sh`.

## Build

`./build.sh` compiles the translations and creates an installable `.plasmoid` file. It needs `gettext` and `zip`.

## Credits and license

Kickoff Tabs is a modified version of KDE's own Kickoff launcher, not an original work:

- **Original:** [Kickoff from Plasma 5.20](https://invent.kde.org/plasma/plasma-desktop/-/tree/Plasma/5.20/applets/kickoff) (tag `v5.20.5` of KDE's plasma-desktop), licensed under GPL-2.0-or-later
- **Original authors:** Martin Gräßlin, Gregor Taetzner, Marco Martin, Sebastian Kügler, Eike Hein, David Edmundson, John Salatas, Mikel Johnson and other KDE contributors. Their copyright notices are kept in the source files.
- **Plasma 6 port:** HASSEL Design Studio, December 2026, with the help of AI (Claude)
- **Inspired by:** [Legacy Kickoff](https://store.kde.org/p/1468103/) by Mikel Johnson, which kept the same menu alive on Plasma 5. No code was taken from that project.

Licensed under [GPL-2.0-or-later](LICENSE). This is an independent project, not an official KDE release.
