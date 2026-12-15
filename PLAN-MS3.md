# Kicked Seven: MS3 plan

MS3 adds the alternative layouts and the extra settings that MS2 left out. As in MS2, **nothing gets published**.

- Mockup canvas (grilled 2026-12-15): https://claude.ai/artifact/WvdzSXa4MyQY93YkeXuNs5. A–C are the three All Programs styles, D is the Layout page per style.

## Scope (from the grilling, 2026-12-15)

- MS3: everything from the old MS3 list except the search position.
- MS4: the search position (in the header, or at the bottom next to the panel like Win7). It gets grilled on its own.
- MS5: the release (the old MS4: cleanup, README, GitHub release).

## Decisions

1. **A new Layout page** sits between General and Sidebar. Each layout choice is a clickable card with a pictogram instead of a radio button.
   - The pictograms are drawn in QML from Kirigami theme colours (`LayoutPictogram.qml`, no asset files), but only after the user approve a proof of concept. If it looks bad, they become SVGs.
   - Sections: **Home** (sidebar side), **Favorites**, **All Programs**, **Search**, **Window**. The layout is drawn in artboard D.
   - General keeps the panel icon and label, the name format, sort, highlight new apps, hover switching and its delay, Configure Search Plugins, and the new avatar checkbox. The three options left broken in MS2 (Sidebar position, the two grid/list radios) leave General.
2. **Own keys, not Kickoff's.** `paneSwap`, `favoritesDisplay` and `applicationsDisplay` get copied over when someone switches from Kickoff via Alternatives, and `favoritesDisplay` defaults to grid there. So MS3 reads new keys, the same way `powerButtons` replaced `systemFavorites`. The old keys stay dead until the MS5 cleanup. `compactMode` stays, since its meaning is unchanged (All Programs).
   - New: `sidebarLeft`, `categoriesLeft`, `favoritesGrid`, `favoritesCompact`, `favoritesDescriptions` (default true), `applicationsGrid`, `searchCompact`, `allProgramsStyle` (0 Replace, 1 Three columns, 2 Tree), `recentApps`, `recentFiles`, `recentOrdering`, `webSearchEntry`, `avatarSwap`. Every Bool defaults to false unless noted.
   - Removed: `favoritesStyle`, `favoritesIconSize`. No migration code: your instances fall back to defaults once.
3. **Home sidebar side** (left/right, default right). The footer mirrors with it: All Programs sits under the favourites and the power buttons under the sidebar. The header never moves.
4. **Category side** (left/right, default right) flips only the All Programs body and its keyboard scheme. The header and footer don't move when you switch pages.
5. **Compact, per section, with no icon size chooser.** Favorites, All Programs and Search each get their own Compact checkbox, which switches off in Touch Mode, as Kickoff's does. Sizes are Kirigami units:
   - list: 32 px (`medium`), compact 22 px (`smallMedium`)
   - grid: 48 px (`large`), compact 32 px (`medium`), with the cell shrinking to match
6. **Favourites**: List or Grid, Compact, and "Show descriptions" (replacing the Style combo). Where the description goes:
   - list: on a second line
   - compact list: inline on the right, Kickoff's way
   - grid: a dimmed line under the name, with the name on one line
   - compact grid: none
7. **All Programs grid**: Kickoff's `ListOfGridsView` (letter sections) for All Applications and a plain grid for each category, with Compact as in decision 5. Arrow keys move inside the grid, and Left/Right at its edge hands off to the category column on whichever side it is.
8. **All Programs style** (default Replace). The interplay is drawn in artboard D.
   - **Replace** (today): the body becomes apps | categories, the power buttons hide, 30 grid units minimum.
   - **Three columns**: apps | categories | sidebar, with the power buttons in the footer. The sidebar stays outermost on the home sidebar's side, and the categories sit between. The minimum is 42 grid units on **both** pages: home gives the extra 12 to the favourites.
   - **Tree** (Win7): only the left column changes, to the apps followed by the categories as folders that expand in place. The sidebar and power buttons stay. Category side and List/Grid are greyed out, and Compact still applies. Keys: ↑/↓ move, →/Enter on a folder expands it and steps in, ← collapses or jumps to the parent, Tab goes to the sidebar. Folders start collapsed. Dont call it "Win7 style" in the UI. Just call it Tree.
9. **Resizable window**: drag-resizable like Kickoff, using Plasma's own popup size memory. Today's size (or 42 grid units in Three columns) is the minimum. The sidebar and category columns keep their 12 grid units and the favourites/apps column takes the extra space, so grids gain columns. Home and All Programs share one size. "Reset menu size" on the Layout page goes back to the minimum.
10. **Recent/Frequent categories** through RootModel's own `showRecentApps`/`showRecentDocs`/`recentOrdering`: "Show applications category" and "Show files category" (both off) plus [Recently used | Often used], placed right after All Applications. In Tree they show up as folders.
11. **Web search entry** (off by default): a fixed last result, "Search the web for "…"", which opens the query through KDE's default web shortcut, or DuckDuckGo when none is set. Step 11 settles how (KUriFilter through `kioclient exec`, or the webshortcuts runner's own match).
12. **Avatar swap** (default off, checkbox on General): hovering or keyboard-focusing a sidebar entry crossfades the avatar to that entry's icon (`Units.longDuration`), and leaving goes back to the avatar.
13. **Translations** as in MS2: new strings into the `.pot`, `de.po` complete, and the 7 drafts extended with `#. machine-drafted`.

## Steps

Every step ends with a check through `tools/shot.sh` and one commit.

1. **Pictogram proof of concept**: `LayoutPictogram.qml` and a throwaway page with the card variants (home side, favourites list/grid, the three All Programs styles). Check: screenshots in Breeze light and dark. **You approve them, or they become SVGs.**
2. **Layout page and keys**: the page with all its sections, the options moved from General, the three dead radios removed, the new keys in `main.xml`, `favoritesStyle`/`favoritesIconSize` gone. Unbuilt options are disabled. Check: General and Layout match artboard D, and the existing options still work.
3. **Home sidebar side**: `sidebarLeft` drives home's BasePage order and the footer. Check: both sides, with Tab order and arrow keys correct, and the header unchanged.
4. **Category side**: a per-page swap flag in BasePage in place of the single `kickoff.paneSwap`, with `categoriesLeft` on the All Programs page. Check: both sides, the TriangleMouseFilter edge follows, and the keys mirror.
5. **Favourites grid**: grid/list, Compact, descriptions as in decision 6. Check: all 8 combinations, plus drag-reorder and Delete in the grid.
6. **All Programs grid**: Kickoff's grid views wired back in, Compact, and the edge handoff. Check: both category sides with the keyboard only, plus search still preselecting.
7. **Three columns**: the style key, the 42 grid unit minimum on both pages, and the power buttons in the All Programs footer. Check: both home sides and both category sides.
8. **Tree**: a flattened folder list on `rootModel` with expand/collapse and its keys, plus context menu and drag from it. Check: everything works with the keyboard only, and folders start collapsed each time All Programs opens.
9. **Resizable window**: minimum sizes, the content column grows, and the Reset button. Check: the size survives a reopen and a Plasma restart, and Reset works.
10. **Recent/Frequent categories**: the three keys bound to RootModel. Check: both orderings, and in Tree.
11. **Web search entry**: pick the mechanism, then add the last entry. Check: it opens the default engine, and DuckDuckGo without one.
12. **Avatar swap**: Check: mouse and Tab focus both swap and restore, and nothing happens while it's off.
13. **Translations**: Check: German and one draft language show the Layout page strings.
14. **Real use** on your panels, alongside MS2's step 9.

## Status (2026-12-15)

Steps 1–13 are done, one commit each. Step 14 (real use) is open, and so is approving the pictograms from step 1. Where the build differs from the plan:

- **Reset menu size** needs one more key, `resetSize`. Plasma reads the saved popup size only at load and saves it on hide, so the button sets the key and the menu shrinks to its minimum the next time it opens. It's untested on a real panel, because the offscreen viewer can't resize popups.
- **Three columns** greys out Category side as well, because the categories always sit between the apps and the sidebar.
- **Recent categories**: RootModel lists them before All Applications, so the category list reorders them with a DelegateModel.
- **Web search** (step 11) reads `DefaultWebShortcut` from `kuriikwsfilterrc` and that provider's `Query=` template, and falls back to DuckDuckGo. A RunnerModel limited to the web shortcuts runner returned nothing. `kioclient exec` wasn't tried because it would open a browser.
- **Delete** removes the selected favourite in both the list and the grid. It's new: the list didn't have it before.
- Tab to the sidebar used to stop on its Loader, so the sidebar never took keys. Fixed in step 3.
- Step 14 (real use) passed after fixes. Kicker before Plasma 6.7 crashes plasmashell when the recent categories are on while it tracks newly installed apps: fixed upstream in plasma-workspace `a9e68980`, which is in 6.7 but not 6.6. Until then the recent categories turn the green "new" dots off. Kicker's `showRootSeparator` property marks 6.7, so this gate lifts by itself, and its comment in `main.qml` can be deleted once 6.7 is the oldest supported Plasma.

## MS4: search position

Moving the search field into the header or to the bottom next to the panel (Win7 style), including the keyboard flow. It gets grilled once MS3 is done.

## MS5: release, repo polishing

- Delete unused Kickoff files and dead config keys (`paneSwap`, `favoritesDisplay`, `applicationsDisplay`, `systemFavorites`, `primaryActions`, …), checking that nothing still loaded depends on them.
- Delete the old installed version from MS1.
- The README.md, with common flags and labels, a custom icon and other common gimmicks found on GitHub. Also note in the README that the repo is looking for people to proof-read the labels in other languages.
- Version, tag, GitHub release with the `.plasmoid`. No KDE Store for now.
- (The old MS4's first item, generic sidebar defaults, was already done in MS2.)
