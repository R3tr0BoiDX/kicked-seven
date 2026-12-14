/*
    SPDX-FileCopyrightText: 2026 Kickoff Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

// Kickoff Seven: the right sidebar. Entries come from SidebarConfig (sidebar.json).
ListView {
    id: root

    property var entries: [
        [{label: "Home", icon: "user-home"}, {label: "Desktop", icon: "user-desktop"},
         {label: "Documents", icon: "folder-documents"}, {label: "Downloads", icon: "folder-download"},
         {label: "Pictures", icon: "folder-pictures"}, {label: "Projekte", icon: "folder-development"},
         {label: "Claude", icon: "folder"}],
        [{label: "Computer", icon: "computer"}, {label: "Network", icon: "folder-network"},
         {label: "System Settings", icon: "preferences-system"}, {label: "Printers", icon: "printer"}],
        [{label: "Discover", icon: "plasmadiscover"}, {label: "Konsole", icon: "utilities-terminal"}],
    ]

    // groups flattened, with a separator entry between them
    model: entries.reduce((all, group, i) => all.concat(i > 0 ? [{separator: true}] : [], group), [])
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    topMargin: Kirigami.Units.smallSpacing
    bottomMargin: Kirigami.Units.smallSpacing
    leftMargin: Kirigami.Units.smallSpacing
    rightMargin: Kirigami.Units.smallSpacing
    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: contentHeight + topMargin + bottomMargin

    delegate: Loader {
        id: entry
        required property var modelData
        width: ListView.view.width - ListView.view.leftMargin - ListView.view.rightMargin
        sourceComponent: modelData.separator ? separatorComponent : itemComponent

        Component {
            id: separatorComponent
            Item {
                implicitHeight: Kirigami.Units.largeSpacing
                KSvg.SvgItem {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.largeSpacing * 2
                    imagePath: "widgets/line"
                    elementId: "horizontal-line"
                }
            }
        }
        Component {
            id: itemComponent
            PC3.ItemDelegate {
                text: entry.modelData.label
                icon.name: entry.modelData.icon
                icon.width: Kirigami.Units.iconSizes.smallMedium
                icon.height: Kirigami.Units.iconSizes.smallMedium
            }
        }
    }
}
