#!/bin/bash
# SPDX-FileCopyrightText: 2026 Kicked Seven contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Take the pictures for the README and the store into docs/pictures, as the made-up user from neutral.sh.
# Needs ImageMagick and ffmpeg. usage: tools/pictures.sh [NAME...]    (all of them without a name)
cd "$(dirname "$0")/.." || exit 1
export out=$PWD/docs/pictures work; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir -p "$out"

# the favourites, and the keyboard focus where a real opening puts it
export START='["dolphin", "kate", "konsole", "gwenview", "okular", "elisa", "kcalc", "spectacle"].forEach(app => kickoff.rootModel.favoritesModel.addFavorite("org.kde." + app + ".desktop")); kickoff.searchField.forceActiveFocus(); '

picture() { # NAME|DARK|SETTINGS PAGE|SIZE|JS|JS2
    IFS='|' read -r name dark page size js js2 <<<"$1"
    [ -z "$page" ] && js="$START$js"
    DARK=$dark SHOT_PAGE=$page SHOT_JS=$js SHOT_JS2=$js2 tools/neutral.sh "$work" env QT_SCALE_FACTOR=2 tools/shot.sh "$work/$name.png" "${size:-1000x760}"
    # the popup's round corners, outline and shadow are drawn by the desktop, so add them here
    s=$(identify -format '%wx%h' "$work/$name.png"); w=${s%x*} h=${s#*x}
    magick "$work/$name.png" \( -size "$s" xc:black -fill white -draw "roundrectangle 0,0 $((w - 1)),$((h - 1)) 12,12" \) -alpha off -compose CopyOpacity -composite \
        -compose over -fill none -stroke '#80808080' -strokewidth 2 -draw "roundrectangle 1,1 $((w - 2)),$((h - 2)) 12,12" \
        \( +clone -background black -shadow 35x14+0+6 \) +swap -background none -layers merge +repage -strip "$out/$name.png"
}
export -f picture

animation() { # home → All Programs → two categories → back → search
    SHOT_AT=11500 SHOT_JS="$START"'
        const top = kickoff.shotFrame();
        Qt.createQmlObject("import QtQuick; import org.kde.kirigami as K; Rectangle { anchors.fill: parent; z: -100; color: K.Theme.backgroundColor }", top);
        const clock = Qt.createQmlObject("import QtQuick; Timer { interval: 100; repeat: true; running: true; property int n: 0 }", kickoff);
        const steps = {10: () => kickoff.allPrograms = true, 24: () => kickoff.sideBar.currentIndex = 3, 36: () => kickoff.sideBar.currentIndex = 6,
            48: () => kickoff.allPrograms = false, 58: () => kickoff.searchField.text = "k", 60: () => kickoff.searchField.text = "ko", 62: () => kickoff.searchField.text = "kon"};
        clock.triggered.connect(() => {
            const n = clock.n++;
            if (n in steps) steps[n]();
            top.grabToImage(r => r.saveToFile("'"$work"'/frame" + String(n).padStart(3, "0") + ".png"));
        })' tools/neutral.sh "$work" env QT_SCALE_FACTOR=1.5 tools/shot.sh "$work/end.png"
    ffmpeg -loglevel error -y -framerate 10 -i "$work/frame%03d.png" -vf 'split[a][b];[a]palettegen=max_colors=96[p];[b][p]paletteuse=dither=none:diff_mode=rectangle' "$out/menu.gif"
}
export -f animation

list='home-light||||
home-dark|1|||
replace||||kickoff.allPrograms = true
columns||||Plasmoid.configuration.allProgramsStyle = 1|kickoff.allPrograms = true
tree||||Plasmoid.configuration.allProgramsStyle = 2|kickoff.allPrograms = true; Qt.callLater(() => kickoff.contentArea.setOpen(2, true, false))
search-bottom||||Plasmoid.configuration.searchBottom = true
settings-layout||ConfigLayout.qml|560x1090|
animation'
[ $# -gt 0 ] && list=$(for n; do grep "^$n" <<<"$list"; done)
tr '\n' '\0' <<<"$list" | xargs -0 -P4 -I{} bash -c '[ -z "$1" ] || if [ "$1" = animation ]; then animation; else picture "$1"; fi' _ {}
ls -la "$out"
