/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Kicked Seven: a card on the Layout page, a small drawing of the menu above its name.
// columns: the menu body from left to right, each {kind, weight}. kind is "list" (icons with a line),
// "grid" (icon tiles), "side" (sidebar entries), "cats" (categories, the first one picked) or "tree".
QQC2.AbstractButton {
    id: root

    property var columns: []
    property bool compact: false // smaller icons in "list" and "grid"
    property bool searchBottom: false // the search field sits in the footer bar instead of the header bar
    property bool sidebarLeft: false // the footer bar mirrors with the sidebar

    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    padding: Kirigami.Units.smallSpacing
    opacity: enabled ? 1 : 0.5

    Accessible.role: Accessible.RadioButton
    Accessible.checkable: true
    Accessible.checked: checked

    background: Rectangle {
        radius: Kirigami.Units.cornerRadius
        color: root.checked ? Qt.alpha(Kirigami.Theme.highlightColor, 0.2) : "transparent"
        border.width: root.visualFocus ? 2 : 1
        border.color: root.visualFocus ? Kirigami.Theme.focusColor
            : root.checked || root.hovered ? Kirigami.Theme.highlightColor : "transparent"
    }

    contentItem: Column {
        spacing: Kirigami.Units.smallSpacing

        Rectangle {
            id: frame
            // one drawing unit, so the drawing scales with the font
            readonly property int u: Math.max(2, Math.round(Kirigami.Units.gridUnit / 6))
            readonly property color ink: Qt.alpha(Kirigami.Theme.textColor, 0.45)
            readonly property color faint: Qt.alpha(Kirigami.Theme.textColor, 0.15)
            anchors.horizontalCenter: parent.horizontalCenter
            width: u * 26
            height: u * 17
            radius: u
            color: Kirigami.Theme.backgroundColor
            border.color: Qt.alpha(Kirigami.Theme.textColor, 0.35)
            Kirigami.Theme.colorSet: Kirigami.Theme.View
            Kirigami.Theme.inherit: false

            // header and footer bars
            Rectangle { x: frame.u; y: frame.u; width: frame.width - 2 * x; height: frame.u * 2; radius: frame.u / 2; color: frame.faint }
            Rectangle { x: frame.u; y: frame.height - frame.u * 3; width: frame.width - 2 * x; height: frame.u * 2; radius: frame.u / 2; color: frame.faint }
            Rectangle { // the search field: after the pin and gear, or in the footer under the favourites
                x: !root.searchBottom ? frame.u * 5 : root.sidebarLeft ? frame.width - width - frame.u * 1.5 : frame.u * 1.5
                y: root.searchBottom ? frame.height - frame.u * 2.5 : frame.u * 1.5
                width: frame.u * (root.searchBottom ? 13 : 10)
                height: frame.u
                radius: height / 2
                color: frame.ink
            }

            Row {
                id: body
                x: frame.u
                y: frame.u * 4
                width: frame.width - 2 * x
                height: frame.height - frame.u * 8
                readonly property real total: root.columns.reduce((sum, c) => sum + (c.weight ?? 1), 0)

                Repeater {
                    model: root.columns
                    delegate: Item {
                        id: column
                        required property var modelData
                        required property int index
                        width: Math.round(body.width * (modelData.weight ?? 1) / body.total)
                        height: body.height
                        clip: true

                        Rectangle { // separator
                            visible: column.index > 0
                            width: 1
                            height: parent.height
                            color: frame.faint
                        }
                        Loader {
                            x: frame.u
                            y: frame.u / 2
                            width: parent.width - 2 * frame.u
                            height: parent.height - frame.u
                            sourceComponent: column.modelData.kind === "grid" ? gridKind : rowsKind
                            property string kind: column.modelData.kind
                        }
                    }
                }
            }

            // rows of an icon (none in "cats") and a line; "cats" picks the first row, "tree" has folders, one of them open
            Component {
                id: rowsKind
                Column {
                    id: rows
                    readonly property string kind: (parent as Loader)?.kind ?? "list"
                    readonly property bool big: kind === "list" && !root.compact
                    readonly property real rowHeight: big ? frame.u * 2 : frame.u * 1.5
                    readonly property real icon: kind === "list" ? rowHeight : frame.u
                    spacing: big ? frame.u : frame.u * 0.75
                    Repeater {
                        model: 8
                        delegate: Rectangle {
                            id: row
                            required property int index
                            readonly property bool indented: rows.kind === "tree" && (index === 3 || index === 4)
                            readonly property bool folder: rows.kind === "tree" && index >= 2 && !indented
                            readonly property bool picked: rows.kind === "cats" && index === 0
                            width: rows.width
                            height: rows.rowHeight
                            radius: frame.u / 2
                            color: picked ? Kirigami.Theme.highlightColor : "transparent"
                            Rectangle {
                                id: dot
                                x: row.indented ? frame.u * 2 : 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: rows.icon
                                height: rows.icon
                                radius: row.folder ? 0 : frame.u / 2
                                color: row.folder ? Kirigami.Theme.neutralTextColor : frame.ink
                                visible: rows.kind !== "cats"
                            }
                            Rectangle {
                                x: dot.visible ? dot.x + dot.width + frame.u / 2 : frame.u / 2
                                anchors.verticalCenter: parent.verticalCenter
                                width: (parent.width - x) * [0.8, 0.55, 0.7, 0.5, 0.65, 0.75, 0.6, 0.7][row.index]
                                height: Math.max(1, frame.u * 0.6)
                                radius: height / 2
                                color: row.picked ? Kirigami.Theme.highlightedTextColor : frame.ink
                            }
                        }
                    }
                }
            }
            Component {
                id: gridKind
                Flow {
                    id: flow
                    readonly property real tile: root.compact ? frame.u * 2 : frame.u * 3
                    spacing: frame.u
                    Repeater {
                        // only whole tiles
                        model: Math.floor((flow.width + flow.spacing) / (flow.tile + flow.spacing))
                            * Math.floor((flow.height + flow.spacing) / (flow.tile + flow.spacing))
                        delegate: Rectangle {
                            width: flow.tile
                            height: width
                            radius: frame.u / 2
                            color: frame.ink
                        }
                    }
                }
            }
        }

        QQC2.Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.text
        }
    }
}
