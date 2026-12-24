# Kicked Seven: MS5 plan

MS5 is the first public release: **0.9 on GitHub and the KDE Store**. It adds no features, only cleanup, one keyboard fix and packaging. It replaces the MS5 list in [PLAN-MS3.md](PLAN-MS3.md), including its "No KDE Store for now".

## Decisions (from the grilling, 2026-12-24)

1. **Version 0.9**, with fixes as 0.9.1, 0.9.2 and so on. The user decides when it becomes 1.0; there's no fixed rule.
2. **Full history goes public** as it is. `db75ba3` (Kickoff 6.6.7 unchanged) lets anyone diff the changes.
3. **Plans and prototype leave the root**: `PLAN*.md` to `docs/plans/`, `prototype/` to `docs/prototype/`, with the links fixed.
4. **Plasma 6.6 and later.** `metadata.json` claims 6.0 today, but only 6.6.7 was ever tested. The newest Plasma gets a load test in a container.
5. **Cleanup removes only what's provably dead.** Kickoff files still in use stay close to the original, so later Kickoff fixes are easy to pull in.
   - Files: `Footer.qml`, `PlacesPage.qml`, and their `qmldir` lines.
   - `computerModel` in `main.qml`, with its `systemApplications` key.
   - Unread keys: `systemFavorites`, `primaryActions`, `paneSwap`, `favoritesDisplay`, `applicationsDisplay`. The `paneSwap` *properties* in `BasePage.qml` and `main.qml` are in use and stay.
6. **Enter on All Programs / Back** gets fixed for search on top (the default). With search at the bottom it already works.
7. **Icon**: the Plasma logo's three dots with a 7 in place of the chevron, for the README, the store and the widget list. The panel button keeps `start-here-kde-symbolic`, so it follows the user's theme.
   - Sketch, viewBox 64: 7 = `M27 6H58V14L43 46H33L47.5 15H27Z`; dots at (18.5, 10.5) r 4 `#fa8865`, (11, 30) r 4.8 `#63c605`, (25.5, 51.5) r 6.5 `#1b89f3`.
   - The 7 was `#3b3f42` on light and `#fcfcfc` on dark. The final icon needs a tile behind it or two versions.
8. **README**, in English, **written with the `/humanizer` skill**, and so is the store text.
   - Content: icon, badges (release, licence, Plasma 6.6+, translations), features, install, settings, known issues, a call for translators, credits to Kickoff's authors, the licence, the icon's origin, and a note that it isn't affiliated with KDE or Microsoft.
   - It doesn't mention Claude.
   - Known issues: the green "new" dots turn off while the recent categories are on (before Plasma 6.7), and a Plasma update can break the private kicker API.
9. **Neutral pictures**: Breeze, a made-up user name, generic apps. Light and dark hero shots, each All Programs style, search at the bottom, the Layout page, and a short GIF.
10. **Translations**: the 7 machine drafts ship and are labelled as such in the README and store text. Corrections come as pull requests or through an issue form.
11. **GitHub Actions** builds on a version tag and attaches the `.plasmoid` to a **draft** release. The user publishes it.
12. **Private repo first**, `R3tr0BoiDX/kicked-seven`, created by the user. It goes public once everything checks out there.
13. **Licence**: GPL-2.0-or-later, inherited from Kickoff.
   - `LICENSE` holds the GPL-2.0 text. `LICENSES/` holds LGPL-2.0 (for the eight LGPL files left after the cleanup), and LGPL-3.0 with GPL-3.0 (for the icon).
   - `build.sh` copies the texts into the `.plasmoid`, because the GPL requires a copy with every download.
   - The copyright holder stays "2026 Kicked Seven contributors". The 18 changed Kickoff files get that line and keep their own licence and authors. `main.xml`, `qmldir`, `Messages.sh` and `tools/` get a full header.
   - The `.po` files state that they're under the project's licence.
   - The icon is LGPL-3.0-or-later with credit to the Breeze icon authors, because its dots come from Breeze's `start-here-kde`. The README says so. Whether the Plasma logo is a registered trademark is unchecked.
14. **Left out**: CONTRIBUTING and changelog files (the release notes are enough), Weblate, and a post asking for testers.
15. **The user's machine**: the third screen's panel is the user's and **must not be touched**. The old `io.github.local.kickedseven` package is still in use there, so it stays until the user has swapped the widget.

## Steps

Every step ends with a check. Steps 2–8 get one commit each.

1. **Kicked Off**: pack `com.github.r3tr0boidx.kickedoff` into an archive in `~/Projekte` (it's the only copy found), then uninstall it. Check: the archive opens, and no panel changed.
2. **Cleanup** as in decision 5. Check: `shot.sh` pictures of home, search, all three styles and every settings page match the ones from before, with no new QML warnings, and `check.js` passes.
3. **Enter fix**. Check: Enter opens All Programs and goes back, with search on top and at the bottom, and still opens the best match while searching.
4. **Icon**: a clean SVG, shown to the user before it's used. Check: readable at 22 px on light and dark. Find out whether the widget list accepts an icon file from the package; if not, it keeps `start-here-kde` there.
5. **Metadata and licences**: version 0.9, minimum Plasma 6.6, website, bug report link, and the licence files and headers from decision 13. Check: it installs and loads on 6.6.7, every file except `metadata.json` names its licence, and the built package contains the licence texts.
6. **Newest Plasma**: load it in a container with the current Plasma release. Check: home, All Programs, search and the settings open without QML errors. Remove the container afterwards.
7. **Pictures, README and docs**: a neutral test user for `shot.sh`, the pictures and GIF, the README through `/humanizer`, the store text, and the moves from decision 3. Check: no personal data in any picture, and every link works.
8. **GitHub files**: the release workflow, a bug form (Plasma version, distro, layout) and a translation form.
   - The workflow runs `check.js`, then `build.sh` with Kickoff's catalogs unpacked from Ubuntu 26.04's `plasma-desktop-data`. It has to fail if they're missing, because container images often leave out translation files.
   - Check: a local container run builds a `.plasmoid` with the same languages as one built here.
9. **Private test**: the user creates the empty private repo, and I push after their OK. Check: the README looks right on GitHub, both forms work, and a throwaway tag produces a draft release whose `.plasmoid` installs and shows German. Delete the tag and the draft.
10. **Release**: tag `v0.9` after the user's OK. The user makes the repo public, publishes the draft, and uploads the `.plasmoid`, text and pictures to the KDE Store. Check: installing through "Get New Widgets" works, and the README links to the store page.
11. **Old package**: once the user has swapped the widget on their third panel, delete `io.github.local.kickedseven` and `~/.config/kicked-seven/`. This doesn't hold up the release.

## Status (2026-12-24)

Steps 1–8 are done, and so are the checks of step 9: the `v0.9` test tag built a draft release whose `.plasmoid` matches a local build, installs and shows German. Steps 10 and 11 wait for the user. Where the build differs from the plan, or found something:

- **Cleanup**: `recentUsageModel` and `frequentUsageModel` in `main.qml` went too, because only `PlacesPage.qml` used them.
- **Icon**: a dark tile, in the package as `contents/icon.svg`. The widget list takes it through `"Icon": "/icon.svg"` (checked in Plasma's source for 6.6 and 6.8, and with its model on 6.6.7).
- **Newest Plasma**: 6.8.4 on Arch opens everything without QML errors. The drag handles on the Sidebar and Power pages show "R…r" there. That's a bug in KDE Frameworks 6.33: a bare Kirigami handle does the same.
- **Pictures**: `tools/pictures.sh` takes them all again, as the made-up user from `tools/neutral.sh`. The store text is in `docs/store.txt`.
- **Release build**: `tools/ci-build.sh` in an Ubuntu 26.04 container gives the same files as a build here, with 62 languages.
- **Step 10** still has to add the link to the store page to the README.
