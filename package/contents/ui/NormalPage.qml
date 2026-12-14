/*
    SPDX-FileCopyrightText: 2021 Noah Davis <noahadvs@gmail.com>
    SPDX-FileCopyrightText: 2026 Kickoff Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami

// Kickoff Seven: home (favourites + sidebar) or All Programs (apps + categories),
// both the same size so the popup never resizes when switching.
EmptyPage {
    id: root
    readonly property real preferredSideBarWidth: Kirigami.Units.gridUnit * 12 + kickoff.backgroundMetrics.rightPadding
    readonly property real preferredContentWidth: Kirigami.Units.gridUnit * 18
    // tall enough for the whole sidebar
    readonly property real preferredPageHeight: Math.max(Kirigami.Units.gridUnit * 25, homePage.implicitSideBarHeight)

    contentItem: HorizontalStackView {
        id: stackView
        focus: true
        reverseTransitions: !kickoff.allPrograms
        // Not using a component, so the home page keeps its state
        initialItem: HomePage {
            id: homePage
            preferredSideBarWidth: root.preferredSideBarWidth
            preferredContentWidth: root.preferredContentWidth
            preferredSideBarHeight: root.preferredPageHeight
        }
        Component {
            id: applicationsPage
            // Created fresh each time, so it always starts on "All Applications"
            ApplicationsPage {
                preferredSideBarWidth: root.preferredSideBarWidth
                preferredContentWidth: root.preferredContentWidth
                preferredSideBarHeight: root.preferredPageHeight
            }
        }
        Connections {
            target: kickoff
            function onAllProgramsChanged() {
                stackView.replace(kickoff.allPrograms ? applicationsPage : homePage)
            }
        }
    }

    footer: StarkFooter {
        id: footer
        sideBarWidth: root.preferredSideBarWidth
        Binding {
            target: kickoff
            property: "footer"
            value: footer
            restoreMode: Binding.RestoreBinding
        }
        // Eat down events to prevent them from reaching the contentArea or searchField
        Keys.onDownPressed: event => {}
    }
}
