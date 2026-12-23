/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2013 2014 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2021 Mikel Johnson <mikel5764@gmail.com>
    SPDX-FileCopyrightText: 2021 Noah Davis <noahadvs@gmail.com>
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.components as PC3

EmptyPage {
    id: root

    // kickoff is Kickoff.qml
    leftPadding: -kickoff.backgroundMetrics.leftPadding
    rightPadding: -kickoff.backgroundMetrics.rightPadding
    topPadding: 0
    bottomPadding: kickoff.searchAtBottom ? 0 : -kickoff.backgroundMetrics.bottomPadding // the bottom row covers it itself
    readonly property var appletInterface: kickoff

    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredWidth: Math.max(implicitWidth, width)
    Layout.preferredHeight: Math.max(implicitHeight, height)

    property alias normalPage: normalPage
    property bool blockingHoverFocus: true
    property var interceptedPosition: null

    /* NOTE: Important things to know about keyboard input handling:
     *
     * - Key events are passed up to parent items until the end is reached.
     * Be mindful of this when using `Keys.forwardTo`.
     *
     * - Keys defaults to BeforeItem while KeyNavigation defaults to AfterItem.
     *
     * - When Keys and KeyNavigation are using the same priority, it seems like
     * the one declared first in the QML file gets priority over the other.
     *
     * - Except for Keys.onPressed, all Keys.on*Pressed signals automatically
     * set `event.accepted = true`.
     *
     * - If you do `item.forceActiveFocus()` and `item` is a focus scope, the
     * children of `item` won't necessarily get focus. It seems like
     * `forceActiveFocus()` is better for forcing a specific thing to be focused
     * while KeyNavigation is better at passing focus down to children of the
     * thing you want to focus when dealing with focus scopes.
     *
     * - KeyNavigation uses BacktabFocusReason (TabFocusReason if mirrored) for left,
     * TabFocusReason (BacktabFocusReason if mirrored) for right,
     * BacktabFocusReason for up and TabFocusReason for down.
     *
     * - KeyNavigation does not seem to respect dynamic changes to focus chain
     * rules in the reverse direction, which can lead to confusing results.
     * It is therefore safer to use Keys for items whose position in the Tab
     * order must be changed on demand. (Tested with Qt 5.15.8 on X11.)
     */

    header: Header {
        id: header
        preferredNameAndIconWidth: normalPage.preferredSideBarWidth
        Binding {
            target: kickoff
            property: "header"
            value: header
            restoreMode: Binding.RestoreBinding
        }
    }

    contentItem: VerticalStackView {
        id: contentItemStackView
        focus: true
        movementTransitionsEnabled: true
        // Not using a component to prevent it from being destroyed
        initialItem: NormalPage {
            id: normalPage
            objectName: "normalPage"
        }

        Component {
            id: searchViewComponent
            KickoffListView {
                id: searchView
                objectName: "searchView"
                mainContentView: true
                // Forces the function be re-run every time runnerModel.count changes.
                // This is absolutely necessary to make the search view work reliably.
                model: kickoff.runnerModel.count ? kickoff.runnerModel.modelForRow(0) : null
                delegate: KickoffListDelegate {
                    width: view.availableWidth
                    isSearchResult: true
                }
                section.property: "group"
                activeFocusOnTab: true
                Keys.onTabPressed: event => {
                    if (kickoff.searchAtBottom) {
                        kickoff.footer.tab(false)
                    } else {
                        kickoff.firstHeaderItem.forceActiveFocus(Qt.TabFocusReason);
                    }
                }
                Keys.onBacktabPressed: event => {
                    if (kickoff.searchAtBottom) {
                        kickoff.footer.tab(true)
                    } else {
                        kickoff.lastHeaderItem.forceActiveFocus(Qt.BacktabFocusReason);
                    }
                }
                readonly property Item above: kickoff.searchAtBottom ? kickoff.header.pinButton : kickoff.searchField
                Keys.onUpPressed: event => {
                    above.forceActiveFocus(Qt.BacktabFocusReason)
                }
                // Kicked Seven: Down past the last result goes to the web search entry, or to the field below
                Keys.onDownPressed: event => {
                    const below = searchView.view.footerItem ?? (kickoff.searchAtBottom ? kickoff.searchField : null)
                    if (below) {
                        below.forceActiveFocus(Qt.TabFocusReason)
                    }
                }
                view.footer: Plasmoid.configuration.webSearchEntry ? webSearchEntry : null
                Component {
                    id: webSearchEntry
                    PC3.ItemDelegate {
                        id: webSearchItem
                        width: searchView.view.availableWidth
                        leftPadding: KickoffSingleton.listItemMetrics.margins.left
                        topPadding: Kirigami.Units.smallSpacing * 2
                        bottomPadding: Kirigami.Units.smallSpacing * 2
                        icon.name: "internet-web-browser"
                        icon.width: Kirigami.Units.iconSizes.medium
                        icon.height: Kirigami.Units.iconSizes.medium
                        text: i18nc("@action:button %1 is what was typed into the search field", "Search the web for “%1”", kickoff.searchField?.text ?? "")
                        hoverEnabled: true
                        background: PlasmaExtras.Highlight {
                            hovered: true
                            visible: webSearchItem.activeFocus || webSearchItem.hovered
                        }
                        onClicked: kickoff.webSearch(kickoff.searchField.text)
                        Keys.onReturnPressed: clicked()
                        Keys.onEnterPressed: clicked()
                        Keys.onTabPressed: event => {
                            event.accepted = kickoff.searchAtBottom
                            if (event.accepted) {
                                kickoff.footer.tab(false)
                            }
                        }
                        Keys.onBacktabPressed: event => {
                            event.accepted = kickoff.searchAtBottom
                            if (event.accepted) {
                                kickoff.footer.tab(true)
                            }
                        }
                        Keys.onDownPressed: event => {
                            event.accepted = kickoff.searchAtBottom
                            if (event.accepted) {
                                kickoff.searchField.forceActiveFocus(Qt.TabFocusReason)
                            }
                        }
                        Keys.onUpPressed: {
                            if (searchView.count > 0) {
                                searchView.currentIndex = searchView.count - 1
                                searchView.currentItem.forceActiveFocus(Qt.BacktabFocusReason)
                            } else {
                                searchView.above.forceActiveFocus(Qt.BacktabFocusReason)
                            }
                        }
                    }
                }
                T.StackView.onActivated: {
                    kickoff.sideBar = null
                    if (kickoff.searchAtBottom) { // the hidden page would take the keys; with search on top it still does
                        kickoff.page = null
                    }
                    kickoff.contentArea = searchView
                }

                Loader {
                    anchors.centerIn: searchView.view
                    width: searchView.view.width - (Kirigami.Units.gridUnit * 4)

                    active: searchView.view.count === 0
                    visible: active
                    asynchronous: true

                    sourceComponent: PlasmaExtras.PlaceholderMessage {
                        id: emptyHint

                        iconName: "edit-none"
                        opacity: 0
                        text: i18nc("@info:status", "No matches") // qmllint disable unqualified

                        Connections {
                            target: kickoff.runnerModel
                            function onQueryFinished() {
                                showAnimation.restart()
                            }
                        }

                        NumberAnimation {
                            id: showAnimation
                            duration: Kirigami.Units.longDuration
                            easing.type: Easing.OutCubic
                            property: "opacity"
                            target: emptyHint
                            to: 1
                        }
                    }
                }
            }
        }

        Connections {
            target: kickoff
            function onExpandedChanged() {
                if (!kickoff.expanded) {
                    root.blockingHoverFocus = true
                    root.interceptedPosition = null
                }
            }
        }

        Connections {
            target: blockHoverFocusHandler
            enabled: blockHoverFocusHandler.enabled && !root.interceptedPosition
            function onPointChanged() {
                root.interceptedPosition = blockHoverFocusHandler.point.position
            }
        }

        Connections {
            target: blockHoverFocusHandler
            enabled: blockHoverFocusHandler.enabled && root.interceptedPosition && root.blockingHoverFocus
            function onPointChanged() {
                if (blockHoverFocusHandler.point.position === root.interceptedPosition) {
                    return;
                }
                root.blockingHoverFocus = false
            }
        }

        HoverHandler {
            id: blockHoverFocusHandler
            enabled: !contentItemStackView.busy && (!root.interceptedPosition || root.blockingHoverFocus)
        }

        Keys.priority: Keys.AfterItem
        // This is here rather than root because events are implicitly forwarded
        // to parent items. Don't want to send multiple events to searchField.
        Keys.forwardTo: kickoff.searchField

        // Kicked Seven: the field can sit in the header or at the bottom, and moves when the setting changes
        readonly property string searchText: kickoff.searchField?.text ?? ""
        onSearchTextChanged: {
            if (searchText.length === 0 && currentItem.objectName !== "normalPage") {
                root.blockingHoverFocus = true
                reverseTransitions = true
                replace(normalPage)
            } else if (searchText.length > 0) {
                if (currentItem.objectName !== "searchView") {
                    reverseTransitions = false
                    replace(searchViewComponent)
                } else {
                    root.blockingHoverFocus = true
                    root.interceptedPosition = null
                    contentItem.currentIndex = 0
                }
            }
        }
    }

    // Kicked Seven: when the setting moves the field, don't leave the focus on the row that went away
    Connections {
        target: kickoff
        function onSearchFieldChanged() {
            (kickoff.contentArea ?? contentItemStackView).forceActiveFocus();
        }
    }

    // Kicked Seven: search at the bottom; the row stays while the results replace NormalPage
    footer: Loader {
        height: item?.implicitHeight ?? 0 // an emptied Loader would keep its last height
        active: kickoff.searchAtBottom
        sourceComponent: SearchFooter {
            id: searchFooter
            Binding {
                target: kickoff
                property: "footer"
                value: searchFooter
                restoreMode: Binding.RestoreNone
            }
        }
    }

    // Kicked Seven: "Reset menu size" on the Layout page; Plasma saves the popup's size when it hides
    Connections {
        target: kickoff
        function onExpandedChanged() {
            const window = root.Window.window;
            if (kickoff.expanded && Plasmoid.configuration.resetSize && window) {
                window.width = window.minimumWidth;
                window.height = window.minimumHeight;
                Plasmoid.configuration.resetSize = false;
            }
        }
    }

    // Kicked Seven: Escape clears the search, then leaves All Programs, then closes
    Keys.onEscapePressed: event => {
        if (kickoff.searchField && kickoff.searchField.text.length > 0) {
            kickoff.searchField.clear();
        } else if (kickoff.allPrograms) {
            kickoff.allPrograms = false;
        } else {
            event.accepted = false;
        }
    }

    Component.onCompleted: {
        rootModel.refresh();
    }
}
