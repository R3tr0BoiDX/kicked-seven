/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels

// Kicked Seven: All Programs as a tree, the Tree style. The applications outside any category first,
// then the categories as folders that open in place. Folders start closed each time it's created.
// Keys: Right/Enter on a folder opens it and steps in, Left closes it or jumps to the parent folder.
KickoffListView {
    id: root

    objectName: "treeView"
    mainContentView: true
    section.property: "_unset" // no letter headers
    focus: true

    property var opened: ({}) // rootModel row -> true for open folders
    property int revision: 0 // bumped when the categories change

    Connections {
        target: kickoff.rootModel
        function onRefreshed() { root.revision++; }
        function onCountChanged() { root.revision++; }
    }

    function role(model: var, name: string): int {
        return model.KItemModels.KRoleNames.role(name);
    }

    // one row of the tree: where it comes from, and what the delegate shows
    function entry(model: var, row: int, depth: int, parentRow: int): var {
        const index = model.index(row, 0);
        const get = name => model.data(index, root.role(model, name));
        const folder = depth === 0 && get("hasChildren") === true;
        const isOpen = folder && root.opened[row] === true;
        return {
            source: model, row, depth, folder, isOpen, parentRow,
            data: {
                display: model.data(index, Qt.DisplayRole),
                decoration: folder ? ((depth === 0 && kickoff.recentIcon(row)) || (isOpen ? "folder-open" : "folder")) : model.data(index, Qt.DecorationRole),
                description: folder ? "" : (get("description") ?? ""),
                url: folder ? "" : (get("url") ?? ""),
                favoriteId: folder ? null : (get("favoriteId") ?? null),
                hasActionList: !folder && get("hasActionList") === true,
                get actionList() { return get("actionList"); },
                isNewlyInstalled: get("isNewlyInstalled") === true,
                isSeparator: false,
            },
        };
    }

    model: {
        root.revision; // dependency
        const rootModel = kickoff.rootModel;
        const apps = [], folders = [];
        for (let row = 0; row < rootModel.count; row++) {
            const index = rootModel.index(row, 0);
            if (rootModel.data(index, role(rootModel, "isSeparator")) === true) {
                continue;
            }
            const e = entry(rootModel, row, 0, -1);
            if (!e.folder) {
                apps.push(e);
                continue;
            }
            const children = rootModel.modelForRow(row);
            if (!children || children.description === "KICKER_ALL_MODEL") {
                continue; // "All Applications" would hold everything again
            }
            folders.push(e);
            if (e.isOpen) {
                for (let child = 0; child < children.count; child++) {
                    if (children.data(children.index(child, 0), role(children, "isSeparator")) !== true) {
                        folders.push(entry(children, child, 1, row));
                    }
                }
            }
        }
        return apps.concat(folders);
    }

    // opens or closes a folder, keeping the selection on it (or on its first app when stepping in)
    function setOpen(index: int, open: bool, stepIn: bool): void {
        const e = model[index];
        const next = Object.assign({}, opened);
        if (open) {
            next[e.row] = true;
        } else {
            delete next[e.row];
        }
        opened = next;
        currentIndex = index + (stepIn ? 1 : 0);
        view.positionViewAtIndex(currentIndex, ListView.Contain);
        currentItem?.forceActiveFocus(Qt.TabFocusReason);
    }

    // Right/Enter on a folder: open it and step in. Left: close the folder, or go up to it from an app inside.
    function forward(index: int): bool {
        const e = model[index];
        if (!e?.folder) {
            return false;
        }
        setOpen(index, true, true);
        return true;
    }
    Keys.onRightPressed: event => event.accepted = root.forward(currentIndex)
    Keys.onLeftPressed: event => {
        const e = model[currentIndex];
        if (e?.isOpen) {
            setOpen(currentIndex, false, false);
        } else if (e?.depth > 0) {
            currentIndex = model.findIndex(f => f.folder && f.row === e.parentRow);
            currentItem.forceActiveFocus(Qt.BacktabFocusReason);
        } else {
            event.accepted = false;
        }
    }

    delegate: KickoffListDelegate {
        id: item
        required property var modelData
        width: ListView.view.availableWidth
        model: modelData.data
        url: modelData.data.url
        decoration: modelData.data.decoration
        description: modelData.data.description
        isMultilineText: false
        sourceModel: modelData.source
        sourceRow: modelData.row
        leftPadding: KickoffSingleton.listItemMetrics.margins.left + modelData.depth * Kirigami.Units.gridUnit * 1.5
        Accessible.role: modelData.folder ? Accessible.TreeItem : Accessible.ListItem

        // a folder opens and closes instead of launching
        action: T.Action {
            onTriggered: {
                if (!item.activeFocus) {
                    return;
                }
                item.view.currentIndex = item.index;
                if (item.modelData.folder) {
                    root.setOpen(item.index, !item.modelData.isOpen, !item.modelData.isOpen);
                } else if (item.sourceModel.trigger(item.sourceRow, "", null) && kickoff.hideOnWindowDeactivate) {
                    kickoff.expanded = false;
                }
            }
        }
    }
}
