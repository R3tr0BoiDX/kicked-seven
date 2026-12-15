/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import org.kde.ksvg as KSvg
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

// Kicked Seven: the right sidebar. Entries come from SidebarConfig (the sidebar setting).
ListView {
    id: root

    model: kickoff.sidebarConfig.entries
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    topMargin: Kirigami.Units.smallSpacing
    bottomMargin: Kirigami.Units.smallSpacing
    leftMargin: Kirigami.Units.smallSpacing
    rightMargin: Kirigami.Units.smallSpacing
    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: contentHeight + topMargin + bottomMargin

    keyNavigationEnabled: true
    keyNavigationWraps: false
    currentIndex: -1
    highlightMoveDuration: 0
    highlight: PlasmaExtras.Highlight {
        hovered: true
        visible: root.activeFocus || root.hoveredEntry
    }
    property bool hoveredEntry: false

    // Kicked Seven: the hovered or keyboard-picked entry, which the header can show instead of the avatar and name
    readonly property var shownEntry: kickoff.expanded && (activeFocus || hoveredEntry) && model[currentIndex]?.icon ? model[currentIndex] : null
    Binding {
        target: kickoff
        property: "sidebarEntry"
        value: root.shownEntry
        when: root.visible
        restoreMode: Binding.RestoreBindingOrValue
    }
    onActiveFocusChanged: {
        if (activeFocus && currentIndex < 0) {
            currentIndex = 0;
        }
    }
    // separators are skipped by keyboard navigation
    onCurrentIndexChanged: {
        const entry = model[currentIndex];
        if (entry && entry.separator) {
            currentIndex += (currentIndex > lastIndex ? 1 : -1);
        }
        lastIndex = currentIndex;
    }
    property int lastIndex: -1
    Keys.onReturnPressed: activateCurrent()
    Keys.onEnterPressed: activateCurrent()
    function activateCurrent(): void {
        const entry = model[currentIndex];
        if (entry && !entry.separator) {
            kickoff.sidebarConfig.activate(entry);
            if (kickoff.hideOnWindowDeactivate) {
                kickoff.expanded = false;
            }
        }
    }

    delegate: Loader {
        id: entry
        required property var modelData
        required property int index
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
                icon.name: entry.modelData.icon ?? ""
                focusPolicy: Qt.NoFocus // the ListView handles the keyboard
                background: null // hover and keyboard both use the ListView's highlight
                topPadding: Kirigami.Units.mediumSpacing
                bottomPadding: Kirigami.Units.mediumSpacing
                leftPadding: Kirigami.Units.mediumSpacing
                hoverEnabled: true
                onHoveredChanged: {
                    const view = entry.ListView.view;
                    view.hoveredEntry = hovered;
                    if (hovered) {
                        view.currentIndex = entry.index;
                    }
                }
                onClicked: entry.ListView.view.activateCurrent()
                icon.width: Kirigami.Units.iconSizes.smallMedium
                icon.height: Kirigami.Units.iconSizes.smallMedium
            }
        }
    }
}
