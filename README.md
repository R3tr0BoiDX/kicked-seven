# <img src="package/contents/icon.svg" width="48" align="absmiddle" alt=""> Kicked Seven

[![Release](https://img.shields.io/github/v/release/R3tr0BoiDX/kicked-seven)](https://github.com/R3tr0BoiDX/kicked-seven/releases)
[![Licence: GPL-2.0-or-later](https://img.shields.io/badge/licence-GPL--2.0--or--later-blue)](LICENSE)
[![Plasma 6.6+](https://img.shields.io/badge/Plasma-6.6%2B-1d99f3)](https://kde.org/plasma-desktop/)
[![Translations: 8 languages](https://img.shields.io/badge/translations-8_languages-brightgreen)](#translations)

A start menu for KDE Plasma, laid out like the one in Windows 7: your favourites on one side, your folders and system settings on the other, and All Programs one click away. It's built on Kickoff, Plasma's own launcher, so search, favourites, drag and drop and the context menus work the way you know them.

[![Get it on the KDE Store](https://img.shields.io/badge/Get_it_on_the-KDE_Store-1d99f3?style=for-the-badge&logo=kde&logoColor=white)](https://www.opendesktop.org/p/2385169/)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/pictures/home-dark.png">
  <img src="docs/pictures/home-light.png" width="565" alt="The menu with favourites on the left and the sidebar with folders and settings on the right">
</picture>

## Features

- Favourites as a list or a grid, with or without descriptions
- A sidebar you can fill yourself: folders, URLs, programs or shell commands, in any order
- Three styles for All Programs
- The search field at the top, or at the bottom next to the power buttons
- Your choice of power buttons; the rest go into a small menu beside them
- Sidebar and categories on either side
- Optional categories for recent or frequently used apps and files, and an optional web search entry
- Everything works from the keyboard, and the menu can be resized
- It follows your Plasma theme, light or dark

<img src="docs/pictures/menu.gif" width="545" alt="Opening All Programs, switching categories, going back and searching">

### All Programs

Replace is the default. The apps and their categories take over the whole menu:

<img src="docs/pictures/replace.png" width="565" alt="All Programs in the Replace style">

Three columns keeps the sidebar next to them:

<img src="docs/pictures/columns.png" width="786" alt="All Programs in the Three columns style">

Tree swaps only the favourites for folders that open in place:

<img src="docs/pictures/tree.png" width="565" alt="All Programs in the Tree style, with the Graphics folder open">

### Search at the bottom

<img src="docs/pictures/search-bottom.png" width="565" alt="The menu with the search field at the bottom, next to the power buttons">

## Install

You need Plasma 6.6 or later.

Right-click the desktop or a panel, choose *Add or Manage Widgets*, then *Get New Widgets*, and search for "Kicked Seven". It's also on the [KDE Store](https://www.opendesktop.org/p/2385169/).

Or download the `.plasmoid` file from the [releases page](https://github.com/R3tr0BoiDX/kicked-seven/releases) and install it with:

```sh
kpackagetool6 -t Plasma/Applet -i kicked-seven-v0.9.plasmoid
```

Use `-u` instead of `-i` to update an installed version.

To replace your current launcher, right-click it, choose *Show Alternatives* and pick Kicked Seven. If you come from Kickoff, your favourites, icon and label carry over.

To build it from source, you need gettext, Python 3 and Plasma's own translations, which come with plasma-desktop:

```sh
git clone https://github.com/R3tr0BoiDX/kicked-seven
cd kicked-seven
tools/install.sh
```

## Settings

Right-click the menu button and choose *Configure Kicked Seven*. There are four pages:

- General has the panel icon and label, how app names are shown, and hover switching with an optional delay.
- Layout has everything about how the menu is arranged. Each choice is a small picture of the result.
- Sidebar is a list you can reorder, extend from presets or edit as JSON.
- Power decides which actions are buttons and which go into the menu.

<img src="docs/pictures/settings-layout.png" width="440" alt="The Layout page of the settings">

## Known issues

- Before Plasma 6.7, the green dots on newly installed apps turn off while the recent categories are on. With both on, Plasma's launcher code crashes; 6.7 fixes that.
- The menu uses Plasma's private launcher code, the same as Kickoff. A Plasma update can break it until there's a new version here. If that happens, please [report it](https://github.com/R3tr0BoiDX/kicked-seven/issues/new/choose) with your Plasma version.

## Translations

Kickoff's own texts are already translated by the KDE community. The texts that Kicked Seven adds come in German and as machine-translated drafts in Brazilian Portuguese, Dutch, French, Italian, Polish, Russian and Spanish. No native speaker has checked the drafts, so expect mistakes.

If you speak one of these languages, or one that's missing, I'd be glad about your help. You can fill in the [translation form](https://github.com/R3tr0BoiDX/kicked-seven/issues/new?template=translation.yml), or send a pull request with your changes to the file in [`po/`](po).

## Credits and licence

Kicked Seven is based on Kickoff from Plasma 6.6.7, written by Martin Gräßlin, Gregor Taetzner, Marco Martin, David Edmundson, Eike Hein, Mikel Johnson, Noah Davis and other KDE contributors. Every file names its authors.

It's licensed under the [GPL-2.0-or-later](LICENSE). Some of Kickoff's files are under the [LGPL-2.0-or-later](LICENSES/LGPL-2.0-or-later.txt), as noted in each of them.

The icon is under the [LGPL-3.0-or-later](LICENSES/LGPL-3.0-or-later.txt). Its three dots come from the Plasma logo in the Breeze icon theme by Uri Herrera and others.

This is an independent project. It isn't affiliated with or endorsed by KDE or Microsoft.
