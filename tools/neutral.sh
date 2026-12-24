#!/bin/sh
# SPDX-FileCopyrightText: 2026 Kicked Seven contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Run a command as the made-up user "Sam Taylor": empty home, default Breeze, only generic apps, own D-Bus session.
# Nothing of yours is visible to it, so its pictures can be published, and several can run at the same time.
# usage: [DARK=1] tools/neutral.sh OUTDIR COMMAND...    (only OUTDIR is writable, e.g. tools/neutral.sh out tools/shot.sh out/home.png)
set -e
out=$(realpath "$1"); shift
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
uid=$(id -u)
{ echo "sam:x:$uid:$(id -g):Sam Taylor:/home/sam:/bin/sh"; grep -v "^[^:]*:[^:]*:$uid:" /etc/passwd; } > "$tmp/passwd"
mkdir "$tmp/apps" "$tmp/config"
for app in firefox gimp org.inkscape.Inkscape vlc audacity systemsettings kdesystemsettings; do
    cp "/usr/share/applications/$app.desktop" "$tmp/apps/" 2>/dev/null || true
done
cp /usr/share/applications/org.kde.*.desktop /usr/share/applications/kcm_*.desktop "$tmp/apps/"
cp "/usr/share/color-schemes/Breeze$([ -n "$DARK" ] && echo Dark || echo Light).colors" "$tmp/config/kdeglobals"
printf '\n[Icons]\nTheme=breeze%s\n[General]\nfont=Noto Sans,10\nsmallestReadableFont=Noto Sans,8\n' "${DARK:+-dark}" >> "$tmp/config/kdeglobals"
# the bus can't ask AppArmor for its policy in here, and must not start services: waiting for the portal takes 25 s
sed '/standard_session_servicedirs/d; s|</busconfig>|<apparmor mode="disabled"/></busconfig>|' /usr/share/dbus-1/session.conf > "$tmp/config/bus.conf"
bwrap --ro-bind / / --dev /dev --proc /proc --unshare-all --die-with-parent --tmpfs /tmp --tmpfs /run/user --perms 0700 --dir "/run/user/$uid" \
    --tmpfs /home --dir /home/sam --bind "$tmp/config" /home/sam/.config \
    --ro-bind "$tmp/passwd" /etc/passwd --ro-bind "$tmp/apps" /usr/share/applications \
    --ro-bind "$root" "$root" --bind "$out" "$out" --chdir "$root" \
    --clearenv --setenv PATH /usr/bin:/bin:/usr/games --setenv HOME /home/sam --setenv USER sam --setenv XDG_RUNTIME_DIR "/run/user/$uid" --setenv XDG_CONFIG_DIRS /etc/xdg \
    --setenv XDG_DATA_DIRS /usr/share --setenv QT_QPA_PLATFORMTHEME kde --setenv LANG en_US.UTF-8 \
    --setenv XDG_CURRENT_DESKTOP KDE --setenv XDG_MENU_PREFIX plasma- --setenv KDE_FULL_SESSION true --setenv KDE_SESSION_VERSION 6 \
    --setenv SHOT_JS "$SHOT_JS" --setenv SHOT_JS2 "$SHOT_JS2" --setenv SHOT_JS3 "$SHOT_JS3" \
    --setenv SHOT_PAGE "$SHOT_PAGE" --setenv SHOT_LANG "$SHOT_LANG" --setenv SHOT_LOG "$SHOT_LOG" --setenv SHOT_AT "$SHOT_AT" \
    dbus-run-session --config-file=/home/sam/.config/bus.conf -- sh -c '
        # the favourites live in its database, which has to be there before the menu starts
        QT_QPA_PLATFORM=offscreen "$(ls /usr/libexec/kactivitymanagerd /usr/lib/*/libexec/kactivitymanagerd 2>/dev/null | head -1)" >/dev/null 2>&1 &
        for _ in 1 2 3 4 5 6 7 8 9 10; do [ -f ~/.local/share/kactivitymanagerd/resources/database ] && break; sleep 0.5; done
        "$@"' sh "$@"
