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

    // Tab: field → favourites or apps → All Programs / Back → categories and/or sidebar → power buttons → header → field,
    // whichever side things are on. While searching, the results and the web search entry take the page's place.
    function tab(back: bool): void {
        const page = kickoff.page, area = kickoff.contentArea, header = kickoff.header;
        const middle = page ? [page.contentAreaItem, page.allProgramsButton, page.sideBarItem, page.extraItem]
            : [area?.count > 0 ? area : null, area?.view.footerItem];
        const stops = [field, ...middle, ...powerRow.focusItems(), header.pinButton, header.configureButton, header.avatar]
            .filter(stop => stop?.visible);
        let at = -1;
        for (let item = root.Window.activeFocusItem; item && at < 0; item = item.parent) { // the innermost stop: the entry is in the results
            at = stops.indexOf(item);
        }
        const next = stops[(Math.max(at, 0) + (back ? -1 : 1) + stops.length) % stops.length];
        // the results' own focus may still be on the web search entry, so pick the selected result
        (next === area && !page ? area.currentItem ?? area : next).forceActiveFocus(back ? Qt.BacktabFocusReason : Qt.TabFocusReason);
    }
    // Left or Right at the field's edge: to the power button next to it, if they're on that side
    function leaveField(toRight: bool): void {
        const buttons = powerRow.focusItems();
        if (toRight === powerOnRight && buttons.length > 0) {
            buttons[powerOnRight === (Application.layoutDirection == Qt.LeftToRight) ? 0 : buttons.length - 1].forceActiveFocus(Qt.TabFocusReason);
        }
    }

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
