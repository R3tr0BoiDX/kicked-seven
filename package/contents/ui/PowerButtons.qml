/*
    SPDX-FileCopyrightText: 2026 Kickoff Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.components as PC3
import org.kde.plasma.core as PlasmaCore
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.plasmoid

// Kickoff Seven: [Shut Down | Lock | ▸], the arrow opens the remaining session actions.
// Only actions the system offers (as reported by SystemModel) are shown.
RowLayout {
    id: root
    spacing: 0

    readonly property var mainIds: ["shutdown", "lock-screen"]

    Kicker.SystemModel {
        id: systemModel
        favoritesModel: kickoff.rootModel.systemFavoritesModel
    }

    // favoriteId -> {row, display, decoration}, refreshed when the model changes
    readonly property var actions: {
        systemModel.count; // dependency
        const idRole = systemModel.KItemModels.KRoleNames.role("favoriteId");
        const result = {};
        for (let row = 0; row < systemModel.count; row++) {
            const index = systemModel.index(row, 0);
            result[systemModel.data(index, idRole)] = {
                row,
                display: systemModel.data(index, Qt.DisplayRole),
                decoration: systemModel.data(index, Qt.DecorationRole),
            };
        }
        return result;
    }

    function openMenu(): void {
        menu.visualParent = moreButton;
        menu.openRelative();
    }

    function trigger(row: int): void {
        systemModel.trigger(row, "", null);
        if (kickoff.hideOnWindowDeactivate) {
            kickoff.expanded = false;
        }
    }

    PC3.Button {
        id: shutdownButton
        Layout.fillWidth: true
        visible: "shutdown" in root.actions
        text: root.actions.shutdown?.display ?? ""
        icon.name: "system-shutdown"
        onClicked: root.trigger(root.actions.shutdown.row)
        Keys.onEnterPressed: clicked()
        Keys.onReturnPressed: clicked()
    }
    Item {
        Layout.fillWidth: !shutdownButton.visible // keep Lock and ▸ on the right
    }
    PC3.Button {
        visible: "lock-screen" in root.actions
        text: root.actions["lock-screen"]?.display ?? ""
        icon.name: "system-lock-screen"
        display: PC3.AbstractButton.IconOnly
        onClicked: root.trigger(root.actions["lock-screen"].row)
        Keys.onEnterPressed: clicked()
        Keys.onReturnPressed: clicked()
        PC3.ToolTip.text: text
        PC3.ToolTip.visible: hovered
    }
    PC3.Button {
        id: moreButton
        visible: menuModel.count > 0
        text: i18n("More session actions")
        icon.name: mirrored ? "arrow-left" : "arrow-right"
        display: PC3.AbstractButton.IconOnly
        Accessible.role: Accessible.ButtonMenu
        onPressed: root.openMenu()
        Keys.onEnterPressed: root.openMenu()
        Keys.onReturnPressed: root.openMenu()
        PC3.ToolTip.text: text
        PC3.ToolTip.visible: hovered
    }

    KItemModels.KSortFilterProxyModel {
        id: menuModel
        sourceModel: systemModel
        filterRowCallback: (sourceRow, sourceParent) => {
            const idRole = systemModel.KItemModels.KRoleNames.role("favoriteId");
            return !root.mainIds.includes(systemModel.data(systemModel.index(sourceRow, 0), idRole));
        }
    }

    Instantiator {
        model: menuModel
        delegate: PlasmaExtras.MenuItem {
            required property int index
            required property var model
            text: model.display
            icon: model.decoration
            onClicked: root.trigger(menuModel.mapToSource(menuModel.index(index, 0)).row)
        }
        onObjectAdded: (index, object) => menu.addMenuItem(object)
        onObjectRemoved: (index, object) => menu.removeMenuItem(object)
    }

    PlasmaExtras.Menu {
        id: menu
        // opens sideways, like Windows 7's shut-down menu
        placement: Plasmoid.location === PlasmaCore.Types.TopEdge
            ? PlasmaExtras.Menu.RightPosedTopAlignedPopup
            : PlasmaExtras.Menu.RightPosedBottomAlignedPopup
    }
}
