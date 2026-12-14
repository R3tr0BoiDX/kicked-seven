/*
    SPDX-FileCopyrightText: 2026 Kickoff Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

// Kickoff Seven: "All Programs" / "Back" under the left column, power buttons under the sidebar.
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

    contentItem: RowLayout {
        spacing: kickoff.backgroundMetrics.spacing

        PC3.ToolButton {
            id: allProgramsButton
            text: kickoff.allPrograms ? i18n("Back") : i18n("All Programs")
            icon.name: kickoff.allPrograms ? "go-previous" : "go-next"
            onClicked: kickoff.allPrograms = !kickoff.allPrograms
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            id: powerRow
            visible: !kickoff.allPrograms
            Layout.preferredWidth: root.sideBarWidth - root.rightPadding
            spacing: 0
            PC3.Button {
                Layout.fillWidth: true
                text: i18n("Shut Down")
                icon.name: "system-shutdown"
            }
            PC3.Button {
                icon.name: "system-lock-screen"
                display: PC3.AbstractButton.IconOnly
                text: i18n("Lock")
            }
            PC3.Button {
                icon.name: "arrow-right"
                display: PC3.AbstractButton.IconOnly
                text: i18n("More")
            }
        }
    }
}
