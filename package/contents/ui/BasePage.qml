/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2021 Mikel Johnson <mikel5764@gmail.com>
    SPDX-FileCopyrightText: 2021 Noah Davis <noahadvs@gmail.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.trianglemousefilter

// Kicked Seven: up to three panes in a row, content | sidebar | extra (extra is outermost on the sidebar's side).
// paneSwap puts the content first (the sidebar on the right in left-to-right). Each page has its own.
FocusScope {
    id: root

    property real preferredSideBarWidth: implicitSideBarWidth
    property real preferredSideBarHeight: implicitSideBarHeight
    property real preferredContentWidth: contentAreaLoader.implicitWidth
    property real preferredExtraWidth: preferredSideBarWidth
    // Kicked Seven: on the home page, Right in the favourites opens All Programs
    property bool rightOpensAllPrograms: false
    property bool paneSwap: true
    readonly property bool sideBarOnRight: (Application.layoutDirection == Qt.RightToLeft) != paneSwap

    property alias sideBarComponent: sideBarLoader.sourceComponent
    property alias sideBarItem: sideBarLoader.item
    property alias contentAreaComponent: contentAreaLoader.sourceComponent
    property alias contentAreaItem: contentAreaLoader.item
    property alias extraComponent: extraLoader.sourceComponent
    property alias extraItem: extraLoader.item
    readonly property alias allProgramsButton: allProgramsButton // shown with search at the bottom

    property alias implicitSideBarWidth: sideBarLoader.implicitWidth
    property alias implicitSideBarHeight: sideBarLoader.implicitHeight

    // the panes in Tab order, and from left to right on screen
    readonly property var panes: (paneSwap ? [contentAreaLoader, sideBarLoader, extraLoader] : [extraLoader, sideBarLoader, contentAreaLoader])
        .filter(pane => pane.item)
    readonly property var visualPanes: (sideBarOnRight ? [contentAreaLoader, sideBarLoader, extraLoader] : [extraLoader, sideBarLoader, contentAreaLoader])
        .filter(pane => pane.item)

    implicitWidth: preferredSideBarWidth + separator.implicitWidth + preferredContentWidth
        + (extraLoader.item ? preferredExtraWidth + separator.implicitWidth : 0)
    implicitHeight: Math.max(preferredSideBarHeight, contentAreaLoader.implicitHeight, extraLoader.implicitHeight)

    // Tab and Backtab walk the panes, then go on to the footer or back to the header
    function tab(pane: Item, back: bool): void {
        if (kickoff.searchAtBottom) {
            kickoff.footer.tab(back);
            return;
        }
        const next = panes[panes.indexOf(pane) + (back ? -1 : 1)];
        if (next) {
            next.item.forceActiveFocus(back ? Qt.BacktabFocusReason : Qt.TabFocusReason); // not the Loader: it keeps the focus itself
        } else if (back) {
            kickoff.lastHeaderItem.forceActiveFocus(Qt.BacktabFocusReason);
        } else {
            kickoff.footer.nextItemInFocusChain().forceActiveFocus(Qt.TabFocusReason);
        }
    }
    // Left and Right go to the pane next to it on screen; at the edge the key goes on to the parent
    function arrow(pane: Item, event: KeyEvent, toRight: bool): void {
        const next = visualPanes[visualPanes.indexOf(pane) + (toRight ? 1 : -1)];
        if (next) {
            next.item.forceActiveFocus();
        } else {
            event.accepted = false;
        }
    }
    // Up goes to the search field, or to the header with search at the bottom: pin above the content, avatar above the other panes
    function up(pane: Item): void {
        (!kickoff.searchAtBottom ? kickoff.searchField : pane === contentAreaLoader ? kickoff.header.pinButton : kickoff.header.avatar)
            .forceActiveFocus(Qt.BacktabFocusReason);
    }
    // Down goes to the footer: All Programs under the content, the power buttons under the other panes
    function down(pane: Item): void {
        (pane === contentAreaLoader || !kickoff.footer.leaveButtons.visible ? kickoff.footer.tabBar
            : kickoff.footer.leaveButtons.nextItemInFocusChain()).forceActiveFocus(Qt.TabFocusReason);
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0
        LayoutMirroring.enabled: root.sideBarOnRight

        Loader {
            id: extraLoader
            Layout.fillHeight: true
            Layout.preferredWidth: root.preferredExtraWidth
            Layout.minimumWidth: root.preferredExtraWidth
            visible: item !== null
            Keys.onTabPressed: event => root.tab(extraLoader, false)
            Keys.onBacktabPressed: event => root.tab(extraLoader, true)
            Keys.onLeftPressed: event => root.arrow(extraLoader, event, false)
            Keys.onRightPressed: event => root.arrow(extraLoader, event, true)
            Keys.onUpPressed: event => root.up(extraLoader)
            Keys.onDownPressed: event => root.down(extraLoader)
        }
        KSvg.SvgItem {
            Layout.fillHeight: true
            visible: extraLoader.visible
            implicitWidth: naturalSize.width
            elementId: "vertical-line"
            svg: KickoffSingleton.lineSvg
        }
        TriangleMouseFilter {
            id: sideBarFilter
            active: Plasmoid.configuration.switchCategoryOnHover
            Layout.fillHeight: true
            Layout.preferredWidth: root.preferredSideBarWidth
            Layout.minimumWidth: root.preferredSideBarWidth
            implicitWidth: root.preferredSideBarWidth
            implicitHeight: root.preferredSideBarHeight
            edge: root.sideBarOnRight ? Qt.LeftEdge : Qt.RightEdge
            blockFirstEnter: true
            Loader {
                id: sideBarLoader
                anchors.fill: parent
                Keys.onTabPressed: event => root.tab(sideBarLoader, false)
                Keys.onBacktabPressed: event => root.tab(sideBarLoader, true)
                Keys.onLeftPressed: event => root.arrow(sideBarLoader, event, false)
                Keys.onRightPressed: event => root.arrow(sideBarLoader, event, true)
                Keys.onUpPressed: event => root.up(sideBarLoader)
                Keys.onDownPressed: event => root.down(sideBarLoader)
            }
        }
        KSvg.SvgItem {
            id: separator
            Layout.fillHeight: true
            implicitWidth: naturalSize.width
            implicitHeight: implicitWidth
            elementId: "vertical-line"
            svg: KickoffSingleton.lineSvg
        }
        ColumnLayout {
            spacing: 0
            Layout.fillWidth: true
            Layout.preferredWidth: root.preferredContentWidth
            Layout.fillHeight: true
            Loader {
                id: contentAreaLoader
                focus: true
                Layout.fillWidth: true
                Layout.fillHeight: true
                Keys.onTabPressed: event => root.tab(contentAreaLoader, false)
                Keys.onBacktabPressed: event => root.tab(contentAreaLoader, true)
                Keys.onLeftPressed: event => root.arrow(contentAreaLoader, event, false)
                Keys.onRightPressed: event => {
                    if (root.rightOpensAllPrograms) {
                        kickoff.allPrograms = true;
                    } else {
                        root.arrow(contentAreaLoader, event, true);
                    }
                }
                Keys.onUpPressed: event => root.up(contentAreaLoader)
                Keys.onDownPressed: event => root.down(contentAreaLoader)
            }
            // Kicked Seven: with search at the bottom, All Programs / Back moves up here from the footer
            KSvg.SvgItem {
                visible: allProgramsButton.visible
                Layout.fillWidth: true
                implicitHeight: KickoffSingleton.lineSvg.horLineHeight
                elementId: "horizontal-line"
                svg: KickoffSingleton.lineSvg
            }
            AllProgramsButton {
                id: allProgramsButton
                visible: kickoff.searchAtBottom
                Layout.topMargin: Kirigami.Units.smallSpacing
                Layout.bottomMargin: Kirigami.Units.smallSpacing
                Layout.leftMargin: kickoff.backgroundMetrics.leftPadding
                Layout.rightMargin: kickoff.backgroundMetrics.rightPadding
                Keys.onTabPressed: event => kickoff.footer.tab(false)
                Keys.onBacktabPressed: event => kickoff.footer.tab(true)
                Keys.onUpPressed: event => kickoff.contentArea.focusLast()
                Keys.onDownPressed: event => kickoff.searchField.forceActiveFocus(Qt.TabFocusReason)
                // to the pane next to it; at the edge nowhere, or the key would end up in the list
                Keys.onLeftPressed: event => { root.arrow(contentAreaLoader, event, false); event.accepted = true; }
                Keys.onRightPressed: event => { root.arrow(contentAreaLoader, event, true); event.accepted = true; }
                Keys.onReturnPressed: clicked()
                Keys.onEnterPressed: clicked()
            }
        }
    }
}
