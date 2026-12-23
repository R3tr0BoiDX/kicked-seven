#! /usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Kicked Seven contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Extract the translatable strings into po/plasma_applet_<id>.pot.
# Works under KDE's scripty (which sets XGETTEXT and podir) and on its own: ./Messages.sh
cd "$(dirname "$0")/package" || exit 1
podir=${podir:-../po}
pot=$podir/plasma_applet_io.github.r3tr0boidx.kickedseven.pot
XGETTEXT=${XGETTEXT:-xgettext --from-code=UTF-8 -C --kde -ci18n -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 --package-name=kicked-seven --msgid-bugs-address=https://github.com/R3tr0BoiDX/kicked-seven/issues}
$XGETTEXT $(find . -name \*.qml -o -name \*.js | sort) -o "$pot"
sed -i '1,4d; 5i # SPDX-FileCopyrightText: 2026 Kicked Seven contributors\n# SPDX-License-Identifier: GPL-2.0-or-later\n# This file is distributed under the same license as Kicked Seven.' "$pot"
