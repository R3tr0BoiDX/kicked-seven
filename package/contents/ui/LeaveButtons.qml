/*
    SPDX-FileCopyrightText: 2020 Mikel Johnson <mikel5764@gmail.com>
    SPDX-FileCopyrightText: 2021 Kai Uwe Broulik <kde@broulik.de>
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.components as PC3
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.plasmoid

import "code/power.js" as PowerActions

RowLayout {
    id: root

    required property real maximumWidth

    // Kicked Seven: the actions SystemModel offers, in the powerButtons order (see ConfigPower.qml):
    // [{row, display, decoration, favoriteId, button}], "button" ones as buttons and the rest in the overflow menu
    property int revision: 0 // bumped whenever SystemModel changes
    readonly property var actions: {
        revision; // dependency
        const order = PowerActions.order(Plasmoid.configuration.powerButtons);
        const idRole = systemModel.KItemModels.KRoleNames.role("favoriteId");
        const all = [];
        for (let row = 0; row < systemModel.count; row++) {
            const index = systemModel.index(row, 0);
            const id = systemModel.data(index, idRole);
            const at = order.findIndex(o => o.id === id);
            all.push({
                row, favoriteId: id,
                display: systemModel.data(index, Qt.DisplayRole),
                decoration: systemModel.data(index, Qt.DecorationRole),
                button: at >= 0 && order[at].button,
                position: at >= 0 ? at : order.length, // anything unknown (save-session) goes last
            });
        }
        return all.sort((a, b) => a.position - b.position);
    }
    // Kicked Seven: with search at the bottom, a tight row drops the captions before the buttons fold into the menu
    property bool dropCaptions: false
    readonly property bool captions: Plasmoid.configuration.showActionButtonCaptions
        && !(dropCaptions && captionedRow.implicitWidth + (buttonActions.length < actions.length ? overflowMenuButtonIconOnly.implicitWidth + spacing : 0) > maximumWidth)
    readonly property var buttonActions: actions.filter(a => a.button)
    readonly property var menuActions: __layout.collapseActionButtons ? actions : actions.filter(a => !a.button)

    function trigger(action: var): void {
        systemModel.trigger(action.row, "", null);
        if (kickoff.hideOnWindowDeactivate) {
            kickoff.expanded = false;
        }
    }

    // Kicked Seven: what the keyboard can reach, in order
    function focusItems(): var {
        const items = [];
        for (let i = 0; i < buttonRepeater.count && !__layout.collapseActionButtons; i++) {
            items.push(buttonRepeater.itemAt(i));
        }
        return overflowMenuButtonIconOnly.visible ? items.concat(overflowMenuButtonIconOnly) : items;
    }
    // Kicked Seven: Left/Right with search at the bottom: past the end on the field's side to the field, at the other end
    // nowhere. With search on top it returns false and does nothing.
    function arrow(button: Item, toRight: bool): bool {
        if (!kickoff.searchAtBottom) {
            return false;
        }
        const items = focusItems();
        const next = items[items.indexOf(button) + (toRight === (Application.layoutDirection == Qt.LeftToRight) ? 1 : -1)];
        if (next) {
            next.forceActiveFocus(Qt.TabFocusReason);
        } else if (toRight !== kickoff.footer.powerOnRight) {
            kickoff.searchField.forceActiveFocus(Qt.TabFocusReason);
        }
        return true;
    }
    function backtab(event: KeyEvent): void {
        event.accepted = kickoff.searchAtBottom;
        if (event.accepted) {
            kickoff.footer.tab(true);
        }
    }

    readonly property var __layout: {
        const allActionsArePrimary = buttonActions.length === actions.length;
        let configuredImplicitWidth_IconOnly = buttonsRepeaterRow.implicitWidth;
        if (!allActionsArePrimary) {
            configuredImplicitWidth_IconOnly += overflowMenuButtonIconOnly.implicitWidth + spacing;
        }
        const collapseActionButtons = configuredImplicitWidth_IconOnly > maximumWidth;
        return {
            allActionsArePrimary,
            collapseActionButtons,
            // the overflow button is always icon-only
            collapseOverflowMenuButton: true,
            overflowMenuButtonIsVisible: collapseActionButtons || !allActionsArePrimary,
        };
    }

    spacing: kickoff.backgroundMetrics.spacing

    Kicker.SystemModel {
        id: systemModel
        favoritesModel: kickoff.rootModel.systemFavoritesModel
        onModelReset: root.revision++
        onRowsInserted: root.revision++
        onRowsRemoved: root.revision++
        onDataChanged: root.revision++
    }

    Item {
        Layout.fillWidth: true // Kicked Seven: keep the buttons together on the right
        // Kicked Seven: an unseen copy of the buttons that always has its captions, to know how wide they'd be
        RowLayout {
            id: captionedRow
            enabled: false
            opacity: 0 // not visible: false, or the layout wouldn't update its size
            spacing: root.spacing
            Repeater {
                model: root.dropCaptions ? root.buttonActions : []
                delegate: PC3.ToolButton {
                    required property var modelData
                    text: modelData.display
                    icon.name: modelData.decoration
                    Accessible.ignored: true
                }
            }
        }
    }

    RowLayout {
        id: buttonsRepeaterRow
        // HACK Can't use `visible` property, as the layout needs to be
        // visible to be able to update its implicit size, which in turn is
        // be used to set collapseActionButtons.
        enabled: !root.__layout.collapseActionButtons
        opacity: !root.__layout.collapseActionButtons ? 1 : 0
        spacing: parent.spacing
        Layout.minimumWidth: 0
        Layout.maximumWidth: root.__layout.collapseActionButtons ? 0 : Infinity // Kicked Seven: folded, it takes no space
        Repeater {
            id: buttonRepeater

            model: root.buttonActions
            delegate: PC3.ToolButton {
                id: actionButton
                required property int index
                required property var modelData

                text: modelData.display
                icon.name: modelData.decoration
                onClicked: root.trigger(modelData)
                display: root.captions ? PC3.AbstractButton.TextBesideIcon : PC3.AbstractButton.IconOnly;

                PC3.ToolTip.text: text
                PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
                PC3.ToolTip.visible: display === PC3.AbstractButton.IconOnly && hovered

                Keys.onTabPressed: event => {
                    if (index === buttonRepeater.count - 1 && !root.__layout.overflowMenuButtonIsVisible) {
                        kickoff.firstHeaderItem.forceActiveFocus(Qt.TabFocusReason)
                    } else {
                        event.accepted = false
                    }
                }
                Keys.onBacktabPressed: event => root.backtab(event)
                Keys.onLeftPressed: event => {
                    if (root.arrow(actionButton, false)) {
                        return
                    }
                    if (Application.layoutDirection === Qt.LeftToRight) {
                        nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
                    } else if (index < buttonRepeater.count - 1 || root.__layout.overflowMenuButtonIsVisible) {
                        nextItemInFocusChain().forceActiveFocus(Qt.TabFocusReason)
                    }
                }
                Keys.onRightPressed: event => {
                    if (root.arrow(actionButton, true)) {
                        return
                    }
                    if (Application.layoutDirection === Qt.RightToLeft) {
                        nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
                    } else if (index < buttonRepeater.count - 1 || root.__layout.overflowMenuButtonIsVisible) {
                        nextItemInFocusChain().forceActiveFocus(Qt.TabFocusReason)
                    }
                }
                Keys.onEnterPressed: clicked()
                Keys.onReturnPressed: clicked()
            }
        }
    }

    // Just like Kirigami.ActionToolBar, it takes two actual instances of a
    // button with different display modes to calculate the layout properly
    // without binding loops.
    component OverflowMenuButton : PC3.ToolButton {
        id: overflowButton
        Accessible.role: Accessible.ButtonMenu
        icon.width: Kirigami.Units.iconSizes.smallMedium
        icon.height: Kirigami.Units.iconSizes.smallMedium
        icon.name: "system-log-out"
        text: i18nc("@title:menu menubutton", "More") // qmllint disable unqualified
        // Make it look pressed while the menu is open
        down: contextMenu.status === PlasmaExtras.Menu.Open || pressed
        Keys.onTabPressed: event => {
            kickoff.firstHeaderItem.forceActiveFocus(Qt.TabFocusReason);
        }
        Keys.onBacktabPressed: event => root.backtab(event)
        Keys.onLeftPressed: event => {
            if (!root.arrow(overflowButton, false) && !mirrored) {
                nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
            }
        }
        Keys.onRightPressed: event => {
            if (!root.arrow(overflowButton, true) && mirrored) {
                nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
            }
        }
        onPressed: {
            contextMenu.visualParent = this;
            contextMenu.openRelative();
        }
    }

    OverflowMenuButton {
        id: overflowMenuButtonIconOnly
        display: PC3.AbstractButton.IconOnly
        visible: root.__layout.overflowMenuButtonIsVisible && root.__layout.collapseOverflowMenuButton

        PC3.ToolTip.text: text
        PC3.ToolTip.visible: hovered || activeFocus
        PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
    }

    Instantiator {
        model: root.menuActions
        delegate: PlasmaExtras.MenuItem {
            required property var modelData

            text: modelData.display
            icon: modelData.decoration
            onClicked: root.trigger(modelData)
        }
        onObjectAdded: (index, object) => contextMenu.addMenuItem(object)
        onObjectRemoved: (index, object) => contextMenu.removeMenuItem(object)
    }

    PlasmaExtras.Menu {
        id: contextMenu
        placement: {
            switch (Plasmoid.location) {
            case PlasmaCore.Types.LeftEdge:
            case PlasmaCore.Types.RightEdge:
            case PlasmaCore.Types.TopEdge:
                return PlasmaExtras.Menu.BottomPosedRightAlignedPopup;
            case PlasmaCore.Types.BottomEdge:
            default:
                return PlasmaExtras.Menu.TopPosedRightAlignedPopup;
            }
        }
    }
}
