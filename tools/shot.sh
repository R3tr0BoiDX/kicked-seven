#!/bin/sh
# SPDX-FileCopyrightText: 2026 Kicked Seven contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Screenshot the open menu: plasmoidviewer runs offscreen and the popup grabs itself (your desktop is not touched).
# usage: [SHOT_JS="kickoff.allPrograms = true"] [SHOT_JS2=...] [SHOT_JS3=...] tools/shot.sh OUT.png [WIDTHxHEIGHT]
# SHOT_AT=12000 takes the picture later than after 8 s. SHOT_LANG=fr shows another language. SHOT_PAGE=ConfigSidebar.qml shoots that settings page instead (as kickoff.shotPage, its cfg_ values loaded).
# SHOT_JS can then edit the page, and "Plasmoid.configuration.sidebar = kickoff.shotPage.cfg_sidebar" plays Apply.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
out=$(realpath -m "$1"); size=${2:-1000x760}
tmp=$(mktemp -d)
# plasmoidviewer saves the widget's settings; restore them so SHOT_JS changes don't leak into the next shot
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/plasmoidviewer-appletsrc
[ -f "$cfg" ] && cp "$cfg" "$tmp/appletsrc"
# Plasma only finds the widget's own translations for an installed package, so the shot runs
# as a separate throwaway widget, installed for this run only
id=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['KPlugin']['Id'])" "$root/package/metadata.json")
shotid=$id.shot
trap '[ -f "$tmp/appletsrc" ] && cp "$tmp/appletsrc" "$cfg"; kpackagetool6 -t Plasma/Applet -r "$shotid" >/dev/null 2>&1; rm -rf "$tmp"' EXIT
"$root/tools/build.sh" "$tmp/package"
sed -i "s/\"$id\"/\"$shotid\"/" "$tmp/package/metadata.json"
for mo in "$tmp"/package/contents/locale/*/LC_MESSAGES/plasma_applet_"$id".mo; do mv "$mo" "${mo%/*}/plasma_applet_$shotid.mo"; done
# open the popup by itself, run the SHOT_JS steps, then grab the popup window and quit
SIZE="$size" OUT="$out" SHOT_PAGE="${SHOT_PAGE:-}" SHOT_JS="${SHOT_JS:-}" SHOT_JS2="${SHOT_JS2:-}" SHOT_JS3="${SHOT_JS3:-}" python3 - "$tmp/package/contents/ui/main.qml" <<'EOP'
import os, sys; p = sys.argv[1]; s = open(p).read(); i = s.rfind('}')
t = """    property var shotPage: null
    property Item shotItem: null
    function shotFrame() { // what to grab: the settings page, or the popup with its padding, which the menu's own item leaves out
        if (shotPage || shotItem) return shotPage || shotItem
        let item = kickoff.fullRepresentationItem // up to the popup's background, below the window's root item
        while (item.parent && item.parent.parent) item = item.parent
        const window = item.Window.window, x = item.x, y = item.y
        shotItem = Qt.createQmlObject('import QtQuick; Item {}', item.parent)
        shotItem.width = window.width; shotItem.height = window.height
        item.parent = shotItem; item.x = x; item.y = y
        return shotItem
    }
"""
page = os.environ["SHOT_PAGE"]
if page:
    w, h = os.environ["SIZE"].split("x")
    t += """    Timer { running: true; interval: 1000; onTriggered: {
        const win = Qt.createQmlObject('import QtQuick; Window { width: %s; height: %s; visible: true }', kickoff)
        const page = Qt.createComponent("%s").createObject(win.contentItem, {width: %s, height: %s})
        for (const key of Plasmoid.configuration.keys()) {
            if ("cfg_" + key in page) page["cfg_" + key] = Plasmoid.configuration[key]
        }
        kickoff.shotPage = page
    } }
""" % (w, h, page, w, h)
else:
    t += "    Timer { running: true; interval: 1500; onTriggered: kickoff.expanded = true }\n"
for n, key in enumerate(["SHOT_JS", "SHOT_JS2", "SHOT_JS3"]):  # each runs after the previous one settled
    if os.environ[key]:
        t += "    Timer { running: true; interval: %d; onTriggered: { %s } }\n" % (3000 + 1500 * n, os.environ[key])
t += """    Timer { running: true; interval: %d; onTriggered: {
        const item = kickoff.shotFrame()
        // the popup frame is drawn outside QML, so put the theme's background colour behind the content
        Qt.createQmlObject('import QtQuick; import org.kde.kirigami as K; Rectangle { anchors.fill: parent; z: -100; color: K.Theme.backgroundColor }', item)
        item.grabToImage(r => { console.log("SHOT saved", r.saveToFile(%s)); Qt.quit() })
    } }
    Timer { running: true; interval: 15000; onTriggered: Qt.quit() }
""" % (int(os.environ.get("SHOT_AT") or 8000), repr(os.environ["OUT"]).replace("'", '"'))
open(p, 'w').write(s[:i] + t + s[i:])
EOP
# the desktop session's menu and theme settings, so favourites and colours match the real menu
env=$(cat "/proc/$(pgrep -u "$(id -u)" -x plasmashell | head -1)/environ" 2>/dev/null | tr '\0' '\n' \
    | grep -E '^(XDG_(MENU_PREFIX|CURRENT_DESKTOP|CONFIG_DIRS|DATA_DIRS)|KDE_FULL_SESSION|KDE_SESSION_VERSION|LANG|LANGUAGE)=' || true)
rm -f "$out"
# the offscreen platform's own screen is only 800x800
echo '{"screens": [{"name": "shot", "x": 0, "y": 0, "width": 3840, "height": 2160, "logicalDpi": 96, "logicalBaseDpi": 96, "dpr": 1}]}' > "$tmp/screen.json"
kpackagetool6 -t Plasma/Applet -r "$shotid" >/dev/null 2>&1 || true
kpackagetool6 -t Plasma/Applet -i "$tmp/package" >/dev/null
env $env ${SHOT_LANG:+LANGUAGE=$SHOT_LANG} QT_FORCE_STDERR_LOGGING=1 QT_QUICK_CONTROLS_STYLE=org.kde.desktop QT_QPA_PLATFORM="offscreen:configfile=$tmp/screen.json" timeout 30 plasmoidviewer -a "$shotid" -f horizontal -l bottomedge -s "$size" \
    </dev/null >"$tmp/pv.log" 2>&1 &
viewer=$! # it ignores Qt.quit(), so stop it once the picture is there
while kill -0 $viewer 2>/dev/null && ! grep -q "SHOT saved" "$tmp/pv.log"; do sleep 0.2; done
kill $viewer 2>/dev/null || true; wait $viewer 2>/dev/null || true
[ -n "$SHOT_LOG" ] && cp "$tmp/pv.log" "$SHOT_LOG"
grep -E "contents\/ui\/|ReferenceError|TypeError: .*kickoff|qml: SHOT" "$tmp/pv.log" | grep -v desktopcontainment || true
[ -s "$out" ] && echo "shot: $out"
