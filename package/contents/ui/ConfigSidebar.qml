/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as QtDialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.iconthemes as KIconThemes

// Kicked Seven: the sidebar editor. The list is written back to cfg_sidebar as JSON on every change.
KCM.ScrollViewKCM {
    id: root

    property string cfg_sidebar
    property string cfg_sidebarDefault

    readonly property SidebarConfig sidebarConfig: SidebarConfig {}
    readonly property alias jsonDialog: jsonDialog
    property string written // the JSON this page wrote last, so its own writes don't reload the list

    function load(): void {
        entries.clear();
        for (const e of sidebarConfig.parse(cfg_sidebar)) {
            entries.append(row(e));
        }
        written = cfg_sidebar;
    }
    onCfg_sidebarChanged: if (cfg_sidebar !== written) load()
    Component.onCompleted: load()

    // entry object -> ListModel row (every row has every role)
    function row(e: var): var {
        return {
            separator: e.separator === true,
            shown: e.visible !== false,
            label: e.label ?? "",
            icon: e.icon ?? "",
            mode: e.run !== undefined ? "run" : "open",
            target: e.run ?? e.open ?? "",
        };
    }

    function save(): void {
        const list = [];
        for (let i = 0; i < entries.count; i++) {
            const r = entries.get(i);
            const e = r.separator ? {separator: true} : {label: r.label, icon: r.icon, [r.mode]: r.target};
            if (!r.shown) {
                e.visible = false;
            }
            list.push(e);
        }
        written = JSON.stringify(list);
        cfg_sidebar = written;
    }

    function add(e: var): void {
        entries.append(row(e));
        save();
        view.positionViewAtEnd();
    }

    ListModel { id: entries }

    view: ListView {
        id: view
        model: entries
        reuseItems: false

        delegate: Item {
            id: delegate
            required property int index
            required property bool separator
            required property bool shown
            required property string label
            required property string icon
            required property string mode
            required property string target

            width: ListView.view.width
            implicitHeight: listItem.implicitHeight

            function set(role: string, value: var): void {
                entries.setProperty(index, role, value);
                root.save();
            }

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
                        onMoveRequested: (oldIndex, newIndex) => entries.move(oldIndex, newIndex, 1)
                        onDropped: root.save()
                    }

                    QQC2.CheckBox {
                        visible: !delegate.separator
                        checked: delegate.shown
                        onToggled: delegate.set("shown", checked)
                        QQC2.ToolTip.text: i18n("Show in the sidebar")
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }

                    QQC2.Button {
                        visible: !delegate.separator
                        icon.name: delegate.icon || "unknown"
                        display: QQC2.AbstractButton.IconOnly
                        text: i18n("Choose icon…")
                        onClicked: {
                            iconDialog.row = delegate.index;
                            iconDialog.open();
                        }
                        QQC2.ToolTip.text: delegate.icon ? i18n("Icon: %1", delegate.icon) : text
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }

                    QQC2.TextField {
                        visible: !delegate.separator
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                        text: delegate.label
                        placeholderText: i18n("Label")
                        onTextEdited: delegate.set("label", text)
                    }

                    QQC2.ComboBox {
                        visible: !delegate.separator
                        model: [i18nc("@item:inlistbox open a place", "Open"), i18nc("@item:inlistbox run a command", "Run")]
                        currentIndex: delegate.mode === "run" ? 1 : 0
                        onActivated: index => delegate.set("mode", index === 1 ? "run" : "open")
                    }

                    QQC2.TextField {
                        visible: !delegate.separator
                        Layout.fillWidth: true
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 10
                        text: delegate.target
                        placeholderText: delegate.mode === "run" ? i18n("Command") : i18n("Folder, file or URL")
                        onTextEdited: delegate.set("target", text)
                    }

                    QQC2.Button {
                        visible: !delegate.separator
                        enabled: delegate.mode === "open"
                        opacity: enabled ? 1 : 0 // keeps the columns aligned
                        icon.name: "document-open-folder"
                        display: QQC2.AbstractButton.IconOnly
                        text: i18n("Choose folder…")
                        onClicked: {
                            folderDialog.row = delegate.index;
                            folderDialog.open();
                        }
                        QQC2.ToolTip.text: text
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }

                    Kirigami.Separator {
                        visible: delegate.separator
                        Layout.fillWidth: true
                    }

                    QQC2.Button {
                        icon.name: "edit-delete-remove"
                        display: QQC2.AbstractButton.IconOnly
                        text: delegate.separator ? i18n("Remove separator") : i18n("Remove entry")
                        onClicked: {
                            entries.remove(delegate.index);
                            root.save();
                        }
                        QQC2.ToolTip.text: text
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                }
            }
        }
    }

    footer: RowLayout {
        spacing: Kirigami.Units.smallSpacing

        QQC2.Button {
            icon.name: "list-add"
            text: i18n("Add Entry")
            onClicked: root.add({label: i18n("New entry"), icon: "folder", open: "~"})
        }
        QQC2.Button {
            icon.name: "insert-horizontal-rule"
            text: i18n("Add Separator")
            onClicked: root.add({separator: true})
        }
        QQC2.Button {
            id: presetButton
            icon.name: "bookmark-new"
            text: i18n("Add Preset")
            down: presetMenu.visible
            onPressed: presetMenu.visible ? presetMenu.close() : presetMenu.popup(presetButton, 0, presetButton.height)

            QQC2.Menu {
                id: presetMenu
                Instantiator {
                    model: Object.values(root.sidebarConfig.presets)
                    delegate: QQC2.MenuItem {
                        required property var modelData
                        text: modelData.label
                        icon.name: modelData.icon
                        onTriggered: root.add(modelData)
                    }
                    onObjectAdded: (index, object) => presetMenu.insertItem(index, object)
                    onObjectRemoved: (index, object) => presetMenu.removeItem(object)
                }
            }
        }
        Item { Layout.fillWidth: true }
        QQC2.Button {
            icon.name: "code-context"
            text: i18n("Edit as JSON…")
            onClicked: jsonDialog.edit()
        }
    }

    Kirigami.Dialog {
        id: jsonDialog
        readonly property alias textArea: jsonArea
        title: i18n("Edit Sidebar as JSON")
        preferredWidth: Kirigami.Units.gridUnit * 30
        preferredHeight: Kirigami.Units.gridUnit * 28
        padding: Kirigami.Units.largeSpacing

        function edit(): void {
            jsonArea.text = JSON.stringify(root.sidebarConfig.parse(root.cfg_sidebar), null, 2);
            open();
        }

        // "" while the text is a valid sidebar, else what's wrong with it
        readonly property string error: {
            try {
                root.sidebarConfig.check(jsonArea.text);
                return "";
            } catch (e) {
                return e.message;
            }
        }

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing
            Kirigami.InlineMessage {
                Layout.fillWidth: true
                type: Kirigami.MessageType.Error
                visible: jsonDialog.error !== ""
                text: jsonDialog.error
            }
            QQC2.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                QQC2.TextArea {
                    id: jsonArea
                    font.family: "monospace"
                    wrapMode: TextEdit.NoWrap
                }
            }
        }

        customFooterActions: [
            Kirigami.Action {
                text: i18n("Apply")
                icon.name: "dialog-ok-apply"
                enabled: jsonDialog.error === ""
                onTriggered: {
                    root.cfg_sidebar = JSON.stringify(root.sidebarConfig.check(jsonArea.text));
                    jsonDialog.close();
                }
            },
            Kirigami.Action {
                text: i18n("Cancel")
                icon.name: "dialog-cancel"
                onTriggered: jsonDialog.close()
            }
        ]
    }

    KIconThemes.IconDialog {
        id: iconDialog
        property int row: -1
        onAccepted: {
            if (iconName) {
                entries.setProperty(row, "icon", iconName);
                root.save();
            }
        }
    }

    QtDialogs.FolderDialog {
        id: folderDialog
        property int row: -1
        readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString()
        onAccepted: {
            // file:///home/me/x -> ~/x, other folders as plain paths
            const url = selectedFolder.toString();
            const path = url === home || url.startsWith(home + "/") ? "~" + url.slice(home.length) : url.replace(/^file:\/\//, "");
            entries.setProperty(row, "target", decodeURIComponent(path) || "~");
            root.save();
        }
    }
}
