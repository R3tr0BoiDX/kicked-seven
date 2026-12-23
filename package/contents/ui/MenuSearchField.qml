/*
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2020 Carl Schwan <carl@carlschwan.eu>
    SPDX-FileCopyrightText: 2021 Mikel Johnson <mikel5764@gmail.com>
    SPDX-FileCopyrightText: 2021 Noah Davis <noahadvs@gmail.com>
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.extras as PlasmaExtras

// Kicked Seven: the search field, taken out of Kickoff's Header.qml. There's only one at a time (kickoff.searchField).
PlasmaExtras.SearchField {
    id: root

    focus: true

    Binding {
        target: kickoff
        property: "searchField"
        value: root
        // there's only one field ever, so don't waste resources
        restoreMode: Binding.RestoreNone
    }
    Connections {
        target: kickoff
        function onExpandedChanged() {
            if (!kickoff.expanded) {
                root.clear()
            }
        }
    }
    onTextEdited: {
        root.forceActiveFocus(Qt.ShortcutFocusReason)
    }
    Keys.priority: Keys.AfterItem
    Keys.forwardTo: {
        const first = kickoff.searchAtBottom ? [upCatcher] : []
        if (kickoff.contentArea === null) {
            return first
        }
        if (kickoff.contentArea instanceof ListOfGridsView) {
            // forward to grid inside of list, or down will skip the whole grid'
            return [...first, kickoff.contentArea.view.currentItem?.view, kickoff.contentArea.view]
        }
        return [...first, kickoff.contentArea.view]
    }
    // Kicked Seven: at the bottom, Up goes to what's right above instead of moving the list's selection: All Programs,
    // or while searching the web search entry or the last result. It gets the key before the list does.
    Item {
        id: upCatcher
        Keys.onUpPressed: event => {
            if (!root.activeFocus) {
                return // forwarded from the header, which has nothing above it
            }
            const above = kickoff.footer.tabBar ?? kickoff.contentArea?.view.footerItem
            if (above) {
                above.forceActiveFocus(Qt.BacktabFocusReason)
            } else if (kickoff.contentArea?.count > 0) {
                kickoff.contentArea.focusLast()
            }
        }
    }

    Keys.onTabPressed: event => {
        kickoff.header.tabSetFocus(event, nextItemInFocusChain(false));
    }
    Keys.onBacktabPressed: event => {
        kickoff.header.tabSetFocus(event, nextItemInFocusChain());
    }
    // Kicked Seven: the results didn't take Down (past the last one): the web search entry
    Keys.onDownPressed: event => {
        const entry = kickoff.contentArea?.view?.footerItem ?? null;
        if (entry) {
            entry.forceActiveFocus(Qt.TabFocusReason);
        } else {
            event.accepted = false;
        }
    }
    Keys.onLeftPressed: event => {
        if (kickoff.searchAtBottom) {
            if (activeFocus) {
                kickoff.footer.leaveField(false)
            }
        } else if (activeFocus) {
            (kickoff.sideBarOnRight ? kickoff.header.configureButton : kickoff.header.avatar).forceActiveFocus(
                Application.layoutDirection === Qt.RightToLeft ? Qt.TabFocusReason : Qt.BacktabFocusReason)
        }
    }
    Keys.onRightPressed: event => {
        if (kickoff.searchAtBottom) {
            if (activeFocus) {
                kickoff.footer.leaveField(true)
            }
        } else if (activeFocus) {
            (kickoff.sideBarOnRight ? kickoff.header.avatar : kickoff.header.configureButton).forceActiveFocus(
                Application.layoutDirection === Qt.RightToLeft ? Qt.BacktabFocusReason : Qt.TabFocusReason)
        }
    }
}
