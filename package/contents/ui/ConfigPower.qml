/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import "code/power.js" as PowerActions

// Kicked Seven: which power actions are buttons, in which order; the rest go into the ↪ menu.
KCM.ScrollViewKCM {
    id: root

    property var cfg_powerButtons
    property var cfg_powerButtonsDefault
    property alias cfg_showActionButtonCaptions: captions.checked

    readonly property var names: ({
        "lock-screen": [i18nc("@option:check power action", "Lock"), "system-lock-screen"],
        "logout": [i18nc("@option:check power action", "Log Out"), "system-log-out"],
        "switch-user": [i18nc("@option:check power action", "Switch User"), "system-switch-user"],
        "suspend": [i18nc("@option:check power action", "Sleep"), "system-suspend"],
        "hibernate": [i18nc("@option:check power action", "Hibernate"), "system-suspend-hibernate"],
        "reboot": [i18nc("@option:check power action", "Restart"), "system-reboot"],
        "shutdown": [i18nc("@option:check power action", "Shut Down"), "system-shutdown"],
    })

    property var written: null // the value this page wrote last, so its own writes don't reload the list

    function load(): void {
        actions.clear();
        for (const o of PowerActions.order(cfg_powerButtons)) {
            actions.append({action: o.id, button: o.button});
        }
        written = cfg_powerButtons;
    }
    onCfg_powerButtonsChanged: if (cfg_powerButtons !== written) load()
    Component.onCompleted: load()

    function save(): void {
        const list = [];
        for (let i = 0; i < actions.count; i++) {
            list.push({id: actions.get(i).action, button: actions.get(i).button});
        }
        written = PowerActions.format(list);
        cfg_powerButtons = written;
    }

    ListModel { id: actions }

    header: QQC2.Label {
        text: i18n("Checked actions are buttons, in this order. The others are in the menu next to them. Actions this computer doesn't offer stay hidden.")
        wrapMode: Text.Wrap
        padding: Kirigami.Units.largeSpacing
    }

    view: ListView {
        id: view
        model: actions
        reuseItems: false

        delegate: Item {
            id: delegate
            required property int index
            required property string action
            required property bool button

            width: ListView.view.width
            implicitHeight: listItem.implicitHeight

            QQC2.ItemDelegate {
                id: listItem
                width: parent.width
                hoverEnabled: false
                down: false

                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Kirigami.ListItemDragHandle {
                        listItem: listItem
                        listView: view
                        onMoveRequested: (oldIndex, newIndex) => actions.move(oldIndex, newIndex, 1)
                        onDropped: root.save()
                    }
                    Kirigami.Icon {
                        source: root.names[delegate.action][1]
                        implicitWidth: Kirigami.Units.iconSizes.smallMedium
                        implicitHeight: implicitWidth
                    }
                    QQC2.CheckBox {
                        Layout.fillWidth: true
                        checked: delegate.button
                        text: root.names[delegate.action][0]
                        onToggled: {
                            actions.setProperty(delegate.index, "button", checked);
                            root.save();
                        }
                    }
                }
            }
        }
    }

    footer: QQC2.CheckBox {
        id: captions
        text: i18nc("@option:check", "Show action button captions") // qmllint disable unqualified
    }
}
