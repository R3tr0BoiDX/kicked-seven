# Kicked Seven: implementation plan

A Plasma 6 application launcher with the Windows 7 / CinnVIIStarkMenu workflow, built from Kickoff's QML so it looks and behaves like a native Plasma widget.

- Prototype canvas: https://claude.ai/artifact/NeGjZZpoFs7mV5UZFGna3f (source in `prototype/`)
- Target: Plasma 6.6.7 on Ubuntu 26.04. Kickoff source: plasma-desktop tag `v6.6.7`, `applets/kickoff/`.
- License GPL-2.0-or-later (inherited from Kickoff). ID `io.github.<account>.kickedseven`; `<account>` gets settled in MS2, and MS1 uses `io.github.local.kickedseven`.

## Decisions (from the grilling, 2026-12-14)

1. QML-only widget, reusing the installed `org.kde.plasma.private.kicker` plugin. A small C++ plugin gets added only if QML hits a wall.
2. **Header row** (Kickoff's `Header.qml`, avatar on the right): pin (keep open), a gear that opens `sidebar.json` in the default editor, the KRunner search field, then the user name and avatar. The header always sits at the top. Just like its in Kickoff right now.
3. **Left column**:
   - Shows Plasma's shared favourites only, as name plus a description line, with 32 px icons.
   - The "All Programs ▸" button sits at the bottom. While a search is active it reads "N results found"; in All Programs it reads "◂ Back".
4. **All Programs**:
   - The sidebar hides and the popup widens.
   - The **apps list is on the left and the categories on the right**: "All Applications" first, then Plasma's categories only.
   - Categories switch on hover, behind a `TriangleMouseFilter` mirrored to `edge: Qt.LeftEdge` plus a short delay.
5. **Search**: KRunner (`RunnerModel`, as Kickoff configures it). Results replaces both column, and the first result is preselected, like its in todays Kickoff.
6. **Right sidebar** (MS1 default; you change it by editing `sidebar.json`):
   - Home, Desktop, Documents, Downloads, Pictures, Projekte, Claude
   - Computer (`dolphin /`), Network (`dolphin remote:/`), System Settings, Printers (`systemsettings kcm_printer_manager`)
   - Discover, Konsole
7. **Power**: [Shut Down | Lock | ▸] at the bottom of the sidebar. The arrow opens a menu of Log Out, Switch User, Sleep, Hibernate and Restart, each shown only if `SystemModel` reports it as available.
8. **Behaviour**:
   - The menu reopens on favourites with the search cleared put preselected.
   - Keyboard: Stark's scheme, mirrored for apps-left/categories-right, and Tab also reaches the sidebar.
   - Context menu and drag and drop come from Kickoff, including each app's recent documents (jump-list style). Delete removes a favourite.
   - Opens with the Super key, follows the Plasma theme with no hardcoded colours, and the popup is resizable.
9. Development uses `plasmoidviewer` (from `plasma-sdk`) plus a second test panel. The real panel stays untouched.
10. The Mint VM with CinnVIIStarkMenu gets built only if a question comes up that the source can't answer. It would go on `/run/media/mirco/Dateien`, never on the SSD.

## Package layout

```
kicked-seven/
  package/
    metadata.json          KPackageStructure Plasma/Applet, X-Plasma-API-Minimum-Version 6.0
    contents/config/main.xml, config.qml
    contents/ui/
      main.qml               from Kickoff: models, compact button, expanded/reset handling
      FullRepresentation.qml rewritten: Header + body (LeftColumn | Sidebar)
      Header.qml             Kickoff's, gear rewired
      LeftColumn.qml         StackLayout: Favorites | AllPrograms | Search, plus bottom button
      FavoritesView.qml      KickoffListView + DropAreaListView on favoritesModel
      AllProgramsView.qml    apps ListView (left) + categories ListView (right) + TriangleMouseFilter
      SearchView.qml         RunnerModel results (Kickoff's search view)
      Sidebar.qml            Repeater over sidebar.json groups, separators, PowerButtons
      PowerButtons.qml       split button on Kicker.SystemModel, PC3.Menu for the rest
      SidebarConfig.qml      reads/creates sidebar.json via the Plasma5Support "executable" engine
      Kickoff*.qml, ActionMenu.qml, KickoffSingleton.qml, ...  copied as needed
      qmldir                 declares the two pragma Singleton files
  prototype/               design canvas source
  PLAN.md
```

Kickoff files we don't need get don't get deleted yet, as they may be become relevant again for MS2.

## sidebar.json (MS1)

Path: `~/.config/kicked-seven/sidebar.json`. The menu creates it with the defaults on first run and re-reads it every time it opens. An invalid file logs a warning and falls back to the defaults, so it never shows an empty sidebar.

```json
{ "groups": [
  [ {"label": "Home", "icon": "user-home", "open": "xdg:HOME"},
    {"label": "Projekte", "icon": "folder-development", "open": "~/Projekte"} ],
  [ {"label": "System Settings", "icon": "preferences-system", "run": "systemsettings"} ]
] }
```

- `open` takes a path, a `~` path, an `xdg:NAME` folder (resolved through QtCore `StandardPaths`) or a URL, and is opened with `Qt.openUrlExternally`.
- `run` is a command line started through the executable engine.
- Reading the file: QML's XHR refuses `file://` reads by default in Qt 6, so the file is read with `cat` through the Plasma5Support `executable` engine. If that proves flaky, this is the trigger for the small C++ plugin (decision 1).

## Status (2026-12-14)

MS0 and MS1 steps 1–8 are done. Step 9 is in progress: Kicked Seven sits on a top test panel on screen 2.

Deviations from the plan, as built:
- Renamed from "Kickoff Seven" to **Kicked Seven** (2026-12-14) to avoid confusion with the original Kickoff.
- The bottom row reuses Kickoff's own `LeaveButtons` in custom mode: Lock and Shut Down as buttons, the rest in the icon-only ↪ overflow menu (decision 7 as revised).
- While searching, the footer hides together with both columns (today's Kickoff behaviour, decision 5). There is no "N results found" label.
- The popup never resizes. Both views are 18 + 12 grid units wide, as in the prototype, so the widen/flicker risk is gone.
- The "Computer" entry opens `/` in the default file manager. The "Network" entry runs `dolphin remote:/`. App entries start through `kstart --application`.
- tools/: `install.sh` builds and installs; `build.sh` bundles translations; `shot.sh` screenshots the open popup in a hidden nested KWin session.

Only checkable on the real panel: Shut Down, Sleep and Restart (the test session offers only Lock, Log Out and Switch User), the sideways power menu, German strings, drag and drop, and the hover feel.

## MS0: Setup

1. `pkexec apt install plasma-sdk` (a password window will appear), then check that `plasmoidviewer` and `kpackagetool6` exist.
2. `git init` in `~/Projekte/kicked-seven` and commit PLAN.md and the prototype.
3. Fetch plasma-desktop at `v6.6.7`, copy `applets/kickoff/*` into `package/contents/ui/`, write `metadata.json` (new ID, name "Kicked Seven") and a `qmldir`, then commit as "Import Kickoff 6.6.7 unchanged".
4. Check: `plasmoidviewer -a package` shows a working, unmodified Kickoff under the new name, and `kpackagetool6 -t Plasma/Applet -i package` installs it.

## MS1: Personal version

Every step ends with a check in plasmoidviewer and one commit.

1. **Skeleton**: the new FullRepresentation with Header on top, the left column and the sidebar, using placeholder content. Check: the layout matches prototype frame A in light and dark themes.
2. **Favourites**: FavoritesView on `rootModel.favoritesModel`, plus drag-reorder, drop-from-apps, Delete and the context menu. Check: pins stay in sync with Kicker/Kickoff.
3. **All Programs**:
   - Toggling between the two views changes the popup width: 320+240 in favourites, 560 in All Programs.
   - Categories come from `rootModel.modelForRow(i)`, and hover switching uses the mirrored TriangleMouseFilter.
   - The bottom button reads Back.
   - Check: moving diagonally from a category to the apps never switches category.
4. **Search**: header field bound to RunnerModel; typing swaps the left column to results and the button shows "N results found"; Escape clears the search, then goes back to favourites, then closes. Check: the calculator, a System Settings page and a file all appear.
5. **Sidebar**: SidebarConfig creates and reads `sidebar.json`, and the gear opens it. Check: an edit shows the next time the menu opens, and a broken file falls back to the defaults.
6. **Power**: split button and Lock button on SystemModel, plus the menu. Check: unavailable actions such as Hibernate are hidden, and Shut Down shows Plasma's confirmation.
7. **Keyboard**: the full scheme from decision 8, with Tab cycling header → left column → sidebar. Check: the whole menu is usable without the mouse.
8. **Reset and polish**:
   - Reset to favourites on close, and the pin keeps the menu open.
   - Resizing remembers its size.
   - All strings in `i18n()`.
   - Check: German locale shows Kickoff's existing translations where the strings are identical.
9. **Real use**: install with `kpackagetool6`, add the widget to a second test panel, and use it for a few days. Swap it into the main panel only when you decide to.

## MS2: Full configurability and release

Out of scope for now. Documenting features for completion and as cautious precaution.

- Settings pages (`config.qml`) for everything: sidebar editor with groups, icons, drag to reorder and show/hide per group (replacing hand-edited `sidebar.json`, which gets migrated); favourites style (description, name only, compact); icon sizes; power actions and Lock button; hover delay; labels; panel button icon and label.
- Alternative layouts: different layout of columns; avatar swap on hover; Recent Files and Frequently used as optional categories; web-search entries; search position (header or next to the panel).
- Anything else that can reasonably be a setting: popup size defaults, the category column side, and whether the sidebar shows in All Programs.
- Translations (`Messages.sh`, .po files); settle `<account>` and the final ID; GitHub repo; KDE Store package (`.plasmoid`) with screenshots.

At the end of MS2, Kickoff files we don't need get deleted, not carried along and the repo is cleaned up from unneeded files.


## Risks

- **Switching from Kickoff via "Alternatives"** copies Kickoff's saved settings into Kicked Seven. A saved `systemFavorites` overrides our Lock + Shut Down default, as happened on the main screen on 2026-12-14. MS2: decide whether to reset the footer keys on first load or keep the user's Kickoff choice.

- **Private API**: the kicker plugin has no stability promise. Pin to the installed version and retest after every Plasma update; a major break triggers the C++ plugin path.
- **Popup resizing while open** (the All Programs widen) may jump or flicker. Fallback: a fixed wide popup, with the sidebar area showing categories.
- **Kickoff's QML is tightly coupled** (KickoffSingleton, focus chains). Unused files stay until the end of MS2, so check that nothing still-loaded depends on them before deleting.
