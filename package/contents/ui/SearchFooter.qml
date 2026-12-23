/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

// The bottom row with search at the bottom: the field and the power buttons. It stays the same on every page
// and while searching; All Programs sits in the page (BasePage). StarkFooter is its counterpart with search on top.
PlasmaExtras.PlasmoidHeading {
    id: root

    // the same names as in StarkFooter; there's no All Programs button while searching
    readonly property Item tabBar: kickoff.page?.allProgramsButton ?? null
    readonly property alias leaveButtons: powerRow
    // like BasePage's sidebar: the field sits under the favourites, the power buttons under the sidebar
    readonly property bool powerOnRight: (Application.layoutDirection == Qt.RightToLeft) === Plasmoid.configuration.sidebarLeft

    position: PC3.ToolBar.Footer
    // the background reaches into the popup's own padding, like the header's
    topPadding: Kirigami.Units.smallSpacing * 2
    bottomPadding: Kirigami.Units.smallSpacing * 2 - kickoff.backgroundMetrics.bottomPadding
    implicitWidth: 0 // never widens the menu, the power buttons give way instead

    contentItem: RowLayout {
        spacing: kickoff.backgroundMetrics.spacing
        LayoutMirroring.enabled: !root.powerOnRight
        // typing on a power button goes to the field; the pages have their own forwarding (FullRepresentation)
        Keys.forwardTo: field.activeFocus ? null : field

        MenuSearchField {
            id: field
            Layout.fillWidth: true
            Layout.minimumWidth: Kirigami.Units.gridUnit * 12
        }
        LeaveButtons {
            id: powerRow
            Layout.fillWidth: false
            dropCaptions: true
            maximumWidth: root.availableWidth - field.Layout.minimumWidth - parent.spacing
            Keys.onUpPressed: event => kickoff.outerPane.forceActiveFocus(Qt.BacktabFocusReason)
            Keys.onDownPressed: event => {} // there's nothing below
        }
    }
}
