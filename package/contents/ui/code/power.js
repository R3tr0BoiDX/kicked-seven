/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library

// Kicked Seven: SystemModel favoriteIds of the actions the Power page offers, in their default order
var ids = ["lock-screen", "logout", "switch-user", "suspend", "hibernate", "reboot", "shutdown"];

// The powerButtons setting ("lock-screen,shutdown,-reboot": buttons in order, "-" for menu entries)
// -> [{id, button}] covering every action; unlisted ones go to the menu, in the default order.
function order(config) {
    var listed = String(config).split(",").filter(function (s) { return s !== ""; })
        .map(function (s) { return {id: s.replace(/^-/, ""), button: s[0] !== "-"}; })
        .filter(function (o, i, all) {
            return ids.indexOf(o.id) >= 0 && all.findIndex(function (p) { return p.id === o.id; }) === i;
        });
    return listed.concat(ids.filter(function (id) { return !listed.some(function (o) { return o.id === id; }); })
        .map(function (id) { return {id: id, button: false}; }));
}

// [{id, button}] -> the powerButtons setting
function format(list) {
    return list.map(function (o) { return (o.button ? "" : "-") + o.id; });
}
