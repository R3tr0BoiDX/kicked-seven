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

// "All Programs" / "Back" on the left, Kickoff's session action buttons on the right.
PlasmaExtras.PlasmoidHeading {
    id: root

    property real sideBarWidth: 0
    // BasePage's focus chain expects these two names
    readonly property alias tabBar: allProgramsButton
    readonly property alias leaveButtons: powerRow

    leftPadding: kickoff.backgroundMetrics.leftPadding
    rightPadding: kickoff.backgroundMetrics.rightPadding
    topPadding: Kirigami.Units.smallSpacing * 2
    bottomPadding: Kirigami.Units.smallSpacing * 2
    topInset: 0
    leftInset: 0
    rightInset: 0
    bottomInset: 0
    position: PC3.ToolBar.Footer

    // mirrors with the home sidebar: All Programs under the favourites, the power buttons under the sidebar
    contentItem: RowLayout {
        spacing: kickoff.backgroundMetrics.spacing
        LayoutMirroring.enabled: Plasmoid.configuration.sidebarLeft

        PC3.ToolButton {
            id: allProgramsButton
            text: kickoff.allPrograms ? i18n("Back") : i18n("All Programs")
            icon.name: kickoff.allPrograms ? "go-previous" : "go-next"
            onClicked: kickoff.allPrograms = !kickoff.allPrograms
            Keys.onUpPressed: event => kickoff.contentArea.forceActiveFocus(Qt.BacktabFocusReason)
            Keys.onBacktabPressed: event => kickoff.lastCentralPane.forceActiveFocus(Qt.BacktabFocusReason)
            Keys.onTabPressed: event => {
                if (powerRow.visible) {
                    event.accepted = false;
                } else {
                    kickoff.firstHeaderItem.forceActiveFocus(Qt.TabFocusReason);
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Kickoff's own action buttons; by default Lock and Shut Down, the rest in its overflow menu
        LeaveButtons {
            id: powerRow
            Layout.fillWidth: false // its own spacer would push the buttons away from the sidebar side
            visible: !kickoff.allPrograms || Plasmoid.configuration.allProgramsStyle !== 0 // Replace hides them
            maximumWidth: root.availableWidth - allProgramsButton.width - parent.spacing
            Keys.onUpPressed: event => {
                kickoff.outerPane.forceActiveFocus(Qt.BacktabFocusReason);
            }
        }
    }
}
