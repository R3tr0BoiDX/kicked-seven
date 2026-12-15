#! /usr/bin/env bash
# Extract the translatable strings into po/plasma_applet_<id>.pot.
# Works under KDE's scripty (which sets XGETTEXT and podir) and on its own: ./Messages.sh
cd "$(dirname "$0")/package" || exit 1
podir=${podir:-../po}
XGETTEXT=${XGETTEXT:-xgettext --from-code=UTF-8 -C --kde -ci18n -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 --package-name=kicked-seven --msgid-bugs-address=https://github.com/r3tr0boidx/kicked-seven/issues}
$XGETTEXT $(find . -name \*.qml -o -name \*.js | sort) -o "$podir/plasma_applet_io.github.r3tr0boidx.kickedseven.pot"
