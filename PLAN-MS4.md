# Kicked Seven: MS4 plan

MS4 adds one option: the search field at the bottom, next to the power buttons, like Windows 7. The default stays on top. **Nothing gets published** (that's MS5).

- Mockups (grilled 2026-12-23): https://claude.ai/artifact/Ce5sNeskwvWAJChcr81rki. Variant A on both pages is the one to build.

## Decisions

1. **Setting**: "Position: Top | Bottom" as two cards in the Layout page's Search section, stored in a new Bool key `searchBottom` (default false). It doesn't follow the panel edge.
2. **Arrangement at the bottom**: the bottom row is [search field | power buttons]. All Programs / Back moves up into the content column, under the favourites or apps. Pin, gear, name and avatar stay in the header.
3. **The bottom row never changes**: it's the same on home, in all three All Programs styles and while searching. All Programs / Back is hidden while searching. With search on top, the power buttons and footer still hide as they do today.
4. **Results** keep today's order: best match on top and preselected, Enter opens it.
5. **Sidebar side**: the bottom row mirrors with it, so the field is under the favourites and the power buttons under the sidebar.
6. **Arrow keys at the bottom**:
   - ↓ in the field moves the selection down from the top, as today.
   - ↑ in the field goes to All Programs / Back, then to the last item. While searching it goes to the web search entry if that's on, otherwise to the last result.
   - ↓ past the last item goes the same way back to the field.
   - ↑ on the first item goes to the header: pin from the content column, avatar from the sidebar.
   - ←/→ at the field's edge goes to the power buttons, and back.
7. **Tab at the bottom**: field → favourites or apps → All Programs / Back → categories and/or sidebar → power buttons → pin, gear, avatar → field. This order holds for either sidebar or category side. While searching: field → results (and web search entry) → power buttons → header.
8. **Tight row**: the field fills the free space and keeps at least 12 grid units. If the power buttons don't fit, they lose their captions first (tooltips stay), then fold into the ↪ menu.
9. **Unchanged**: minimum menu size, Escape, avatar swap, web search entry, and everything with search on top.

## How it gets built

- The field moves out of `Header.qml` into its own `MenuSearchField.qml`, loaded in either the header or the bottom row. `FullRepresentation.qml` then listens to `kickoff.searchField` instead of `header.searchText`.
- The results replace `NormalPage` together with its footer. So the bottom row becomes `FullRepresentation`'s footer, and `StarkFooter` is only used with search on top. The new row keeps the names `tabBar` and `leaveButtons`, which `BasePage` relies on.
- The All Programs / Back button goes into `BasePage`'s content column, so it slides along with its page.
- Two traps: the bottom row sits outside the area that forwards typing to the field, so it needs its own forwarding. And the field passes ↑ to the list first, so at the bottom it has to catch ↑ itself.

## Steps

Every step ends with a check through `tools/shot.sh` and one commit.

1. **Setting and pictograms**: `searchBottom`, the two cards (disabled until step 3), and the field drawn in every pictogram where it's set. Check: the Layout page with both values, light and dark.
2. **Field as its own component**: no visible change. Check: screenshots of home and search match the ones from before, and typing, clearing on close and Escape still work.
3. **Bottom row**: the row, the All Programs / Back button in the content column, and the cards enabled. Check: home, search and all three styles, with both sidebar sides and both category sides. Switching the setting works without a Plasma restart, and the menu's minimum size stays the same.
4. **Tight row**: captions first, then ↪. Check: 2, 3 and 7 buttons in German at the minimum width, with the field never under 12 grid units.
5. **Keyboard**: decisions 6 and 7. Check: every stop in both directions on home, in each style and while searching, and with the sidebar on the left. Search on top behaves as before.
6. **Translations**: the new strings in the `.pot`, `de.po` complete, the 7 drafts extended with `#. machine-drafted`. Check: the Layout page in German and one draft language.
7. **Real use** on your panels with Bottom switched on: key presses, hover, drag and drop into the favourites, and the ↪ menu.

## Status (2026-12-23)

All steps are done. Steps 1–6 were checked in the offscreen viewer; step 7 (real use on the panel, with Bottom switched on) passed without fixes.

- The Tab order at the bottom is one list, `tab()` in `SearchFooter.qml`.
- At the minimum size in German, two power buttons keep their captions; three or more lose them.
- Enter on All Programs / Back works with search at the bottom. With search on top it still does nothing, as before.

## After MS4

MS5 is the release, as listed in [PLAN-MS3.md](PLAN-MS3.md).
