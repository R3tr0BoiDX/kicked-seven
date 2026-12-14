#!/bin/sh
# Screenshot the open menu in a hidden, nested KWin session (your desktop is not touched).
# usage: [SHOT_JS="kickoff.allPrograms = true"] [SHOT_JS2=...] [SHOT_JS3=...] tools/shot.sh OUT.png [WIDTHxHEIGHT]
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
out=$(realpath -m "$1"); size=${2:-1000x760}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
"$root/tools/build.sh" "$tmp/package"
# open the popup by itself, so no click is needed
SHOT_JS="${SHOT_JS:-}" SHOT_JS2="${SHOT_JS2:-}" SHOT_JS3="${SHOT_JS3:-}" python3 - "$tmp/package/contents/ui/main.qml" <<'EOP'
import os, sys; p = sys.argv[1]; s = open(p).read(); i = s.rfind('}')
js = os.environ["SHOT_JS"]
t = "    Timer { running: true; interval: 1500; onTriggered: kickoff.expanded = true }\n"
if js: t += "    Timer { running: true; interval: 3000; onTriggered: { %s } }\n" % js
js2 = os.environ["SHOT_JS2"]  # runs after SHOT_JS has settled
if js2: t += "    Timer { running: true; interval: 4500; onTriggered: { %s } }\n" % js2
js3 = os.environ["SHOT_JS3"]
if js3: t += "    Timer { running: true; interval: 6000; onTriggered: { %s } }\n" % js3
open(p, 'w').write(s[:i] + t + s[i:])
EOP
cat > "$tmp/run.sh" <<EOS
#!/bin/sh
plasmoidviewer -a "$tmp/package" -f horizontal -l bottomedge -s $size > "$tmp/pv.log" 2>&1 &
sleep 8
spectacle -b -n -f -o "$out" >/dev/null 2>&1
sleep 1
kill %1 2>/dev/null
EOS
chmod +x "$tmp/run.sh"
w=${size%x*}; h=${size#*x}
timeout 40 dbus-run-session -- kwin_wayland --virtual --no-lockscreen --width $((w+80)) --height $((h+120)) --socket "ks-$$" --exit-with-session "$tmp/run.sh" >/dev/null 2>&1 || true
grep -E "package\/contents|ReferenceError|TypeError: .*kickoff|qml: SHOT" "$tmp/pv.log" | grep -v desktopcontainment || true
[ -s "$out" ] && echo "shot: $out"
