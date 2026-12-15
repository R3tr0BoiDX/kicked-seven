/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

// Kicked Seven: the "Search the web" entry. KDE's default web shortcut (System Settings > Web Search
// Keywords) is a search provider file with a Query= template; without one, DuckDuckGo.
.pragma library

// prints the default provider's Query= line (without "Query="), or nothing
const command = "k=$(kreadconfig6 --file kuriikwsfilterrc --group General --key DefaultWebShortcut); "
    + "[ -n \"$k\" ] && f=$(qtpaths6 --locate-file GenericDataLocation \"kf6/searchproviders/$k.desktop\") "
    + "&& sed -n 's/^Query=//p' \"$f\" | head -1";

// the URL for query, from what command printed
function url(template, query) {
    const q = encodeURIComponent(query);
    const t = template.trim();
    // \{@} (written \\{@} in the file) and \{0} both stand for the whole query
    return t ? t.replace(/\\+\{[@0]\}/g, q) : "https://duckduckgo.com/?q=" + q;
}
