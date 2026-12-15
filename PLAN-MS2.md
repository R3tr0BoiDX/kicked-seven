# Kicked Seven: MS2 plan

MS2 replaces hand-editing with a real settings dialog. **Nothing gets published in MS2**. Publishing waits until it's polished the way the user says so (see Release below).

## Scope (from the grilling, 2026-12-15)

- MS2 covers settings for the features that exist today, plus release prep (ID, authors, translations, README).
- MS3 covers alternative layouts and the extra settings.
- The release (MS4) covers cleanup, GitHub and the release itself, and happens once the user and you calls it polished.

## Decisions

1. **Sidebar config moves into the widget config**, in a `sidebar` String key in `main.xml` that holds JSON.
   - Empty means the built-in defaults, which live in one place in QML and double as the editor's presets.
   - The `cat`/executable-engine reading and the file creation in `SidebarConfig.qml` go away. Each widget instance has its own sidebar.
   - No migration code ships: I copy the existing `~/.config/kicked-seven/sidebar.json` into the key by hand, once.
2. **The format becomes a flat list**, with groups as the runs between separators:
   ```json
   [ {"label": "Home", "icon": "user-home", "open": "xdg:HOME"},
     {"label": "Projekte", "icon": "folder-development", "open": "~/Projekte", "visible": false},
     {"separator": true},
     {"label": "System Settings", "icon": "preferences-system", "run": "systemsettings"} ]
   ```
   `open` and `run` mean the same as in MS1. `visible` defaults to true. Invalid JSON logs a warning and falls back to the defaults, as before.
3. **The header gear opens the widget's settings dialog** (`Plasmoid.internalAction("configure")`).
4. **The settings dialog has three pages: General, Sidebar and Power.** Plasma adds Keyboard Shortcuts by itself.
5. **Sidebar page**:
   - Each row has a drag handle, a visible checkbox, an icon (KDE icon picker), a label, an [Open | Run] combo plus a target field, and a remove button. In Open mode a folder button opens a folder picker.
   - Below the list: Add entry, Add separator, and Add preset ▾ which holds resonable default links most users would want. Do not tailor it to this machine or users need. The presets are generic defaults. Look up what CinnVIIStarkMenu and the Windows 7 menu had as possible options available.
   - An "Edit as JSON…" button opens a dialog with a text area. It refuses to save invalid JSON and shows the parse error.
6. **Power page**:
   - A new `powerButtons` key, default `lock-screen,shutdown`.
   - The footer no longer reads `systemFavorites`/`primaryActions`, so switching from Kickoff via Alternatives can't override our default (resolves the PLAN.md risk). Favourites, icon and label still carry over.
   - Every action (Lock, Log Out, Switch User, Sleep, Hibernate, Restart, Shut Down) gets a checkbox and is drag-reorderable. Checked actions become buttons in that order, the rest go into the ↪ menu, and anything SystemModel reports unavailable stays hidden.
   - Kickoff's "Show action button captions" moves here.
7. **General page**, Kickoff's options checked one by one:
   - Kept as they are: panel icon and text label, "Show applications as" name format, sort alphabetically, highlight newly installed apps, Configure Search Plugins.
   - "Use compact list item style" stays but now governs **All Programs and search only**, and it still switches off in Touch Mode. This option will move to a new page in MS3.
   - "Switch categories when hovering over them" (relabelled, default on), with a new **hover delay** (ms, default today's value) directly below, greyed out while hover switching is off.
   - New **Favourites** section with a style (name + description, the default / name only / compact) and an icon size (24 / 32 by default / 48). Both ignore compact mode.
   - **Stay on the page, broken, until MS3**: Sidebar position (`paneSwap`, hard-coded true), Show favorites grid/list (`favoritesDisplay`, the home view is always a list) and Show other applications grid/list (`applicationsDisplay`, the other applications view is always a list).
8. **ID** `io.github.r3tr0boidx.kickedseven`. The authors are Mirco Janisch <mirco@janisch.it> first, then Kickoff's Martin Graesslin and Mikel Johnson. The test-panel instance has to be re-added once after the ID changes.
9. **Translations**:
   - `Messages.sh` writes `po/plasma_applet_io.github.r3tr0boidx.kickedseven.pot`, and `de.po` stays complete.
   - Machine drafts for fr, es, it, pt_BR, nl, pl and ru are marked with a `#. machine-drafted` comment. They aren't flagged fuzzy, because `msgfmt` drops fuzzy entries.
   - Kickoff's installed catalogs are still merged in by `build.sh`.
11. Unused Kickoff files and dead config keys stay until MS4.

## Steps

Every step ends with a check in plasmoidviewer and one commit.

1. **Fix `tools/shot.sh`**: the nested `kwin_wayland --virtual` hangs at the moment. Check: a screenshot of the home view and one of All Programs.
2. **ID and authors**: new ID in `metadata.json` and wherever `build.sh`/`install.sh` depend on it; reinstall and re-add the widget to a test panel. Check: it loads under the new ID with German strings.
3. **Sidebar from config**: `sidebar` key, flat format, QML defaults, the `cat` path removed, the gear opens settings, your JSON copied over. Check: an empty key shows the defaults, your entries show after the copy, and a broken key falls back to the defaults.
4. **Sidebar page**: the list editor with drag, visibility, icon picker, Open/Run, folder picker and presets. Check: add, reorder, hide and remove all show the next time the menu opens, and Defaults resets it.
5. **Edit as JSON**: the dialog with validation. Check: invalid JSON can't be applied, and valid JSON round-trips through the list editor.
6. **Power page**: the `powerButtons` key, LeaveButtons reading it, checkboxes plus drag, captions. Check: reordering changes the buttons, unchecked actions land in ↪, and a config carrying Kickoff's `systemFavorites` still shows Lock + Shut Down.
7. **General page**: compact mode limited to All Programs and search, the hover delay wired into the category switching, the favourites style and icon size, and the relabelling. Check: every option visibly changes something except the three left broken for MS3.
8. **Translations**: Messages.sh, the `.pot`, a complete `de.po`, the 7 drafts. Check: German and one draft language show the new settings strings.
9. **Real use** on the test panel, then on the main panel when you decide.

After each step, do a reasonable commit.

## Status (2026-12-15)

Steps 1–8 are done, each checked with `tools/shot.sh` (which can now also shoot a settings page, see its header). Step 9 is open.

Deviations, as built:
- **Panels**: your three bottom panels still run the old `io.github.local.kickedseven` package, which stays installed until they move over. The new ID is installed next to it. Your sidebar, converted to the flat format (`app` entries became `run`), still has to go into those instances' `sidebar` key.
- **Defaults**: the built-in sidebar is already generic: Home, Documents, Pictures, Music, Downloads | Computer, Network | System Settings, Printers, Default Applications. That covers MS4's first item. The presets add Desktop, Videos, Recent Files, Trash, Discover, Terminal, System Monitor, Help and Run Command.
- **powerButtons** keeps the menu order too: plain ids are buttons, ids starting with `-` go to the menu (`lock-screen,shutdown,-reboot,…`). Missing ids go to the menu in the default order.
- **Hover delay**: "Wait before switching" (off by default, which keeps the instant switching from before) makes a category open only after the mouse rested on it for the set time (300 ms by default). The TriangleMouseFilter keeps its built-in 300 ms for diagonal moves.
- **Translations**: each `po/<lang>.po` holds only the strings Kickoff's catalog doesn't cover. Plasma finds a widget's own catalog only when the widget is installed, so `shot.sh` installs a throwaway `….shot` copy for each run.
- `run` entries start detached, with input and output on /dev/null. They used to inherit the executable engine's pipes, which get closed right away, so an app that printed anything (System Settings, for one) died a few seconds after starting.
- `tools/check.js` checks the powerButtons parsing (`node tools/check.js`).

## MS3: alternative layouts and extra settings

- **Category column side** (left/right), giving `paneSwap`'s "Sidebar position" a meaning again. It mirrors only All Programs and its keyboard scheme, not the header.
- **Favourites grid**: a grid style on the home view, which makes "Show favorites in a grid" work.
- **All Programs grid**: fix `applicationsDisplay` = grid, including the keyboard scheme and Tab handoff.
- From the old MS2 list: avatar swap on hover, Recent Files and Frequently Used as optional categories, web-search entries, search position (header or next to the panel), popup size defaults, and whether the sidebar shows in All Programs.

## MS4: release, repo polishing

- Make the default entries in the sidebar generic and not tailored to this machine or user. Ideally, make it a reasonable set of default options inspired by the default options Windows 7 had there, but adapted to Plasma.
- Delete unused Kickoff files and dead config keys, checking that nothing still loaded depends on them.
- The README.md, with common flags and labels, a custom icon and other common gimmicks found on GitHub. Also note down in the README, that the repo is looking for people to proof-read the labels of other languages.
- Version, tag, GitHub release with the `.plasmoid`. No KDE Store for now.
