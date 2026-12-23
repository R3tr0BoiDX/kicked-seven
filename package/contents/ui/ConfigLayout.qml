/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid

// Kicked Seven: where things sit and how they look. Each choice is a card with a drawing of the menu.
KCM.SimpleKCM {
    id: root

    property bool cfg_sidebarLeft
    property bool cfg_favoritesGrid
    property bool cfg_favoritesCompact
    property bool cfg_favoritesDescriptions
    property int cfg_allProgramsStyle
    property bool cfg_categoriesLeft
    property bool cfg_applicationsGrid
    property bool cfg_compactMode
    property bool cfg_recentApps
    property bool cfg_recentFiles
    property int cfg_recentOrdering
    property bool cfg_searchBottom
    property bool cfg_searchCompact
    property bool cfg_webSearchEntry

    readonly property bool tree: cfg_allProgramsStyle === 2
    readonly property bool threeColumns: cfg_allProgramsStyle === 1

    // drawing columns: a pane and the sidebar (or categories), the pane first unless flipped
    function pair(pane: string, other: string, otherFirst: bool): var {
        const cols = [{kind: pane, weight: 3}, {kind: other, weight: 2}];
        return otherFirst ? cols.reverse() : cols;
    }
    readonly property string favKind: cfg_favoritesGrid ? "grid" : "list"
    readonly property string appsKind: cfg_applicationsGrid ? "grid" : "list"

    // a row of cards, one per option ({text, columns, value}, and searchBottom or sidebarLeft where the option sets it)
    component Choice: RowLayout {
        id: choice
        property var options: []
        property var value
        property bool compact: false
        signal picked(var value)
        spacing: Kirigami.Units.smallSpacing
        Repeater {
            model: choice.options
            delegate: LayoutPictogram {
                required property var modelData
                text: modelData.text
                columns: modelData.columns
                compact: choice.compact
                searchBottom: modelData.searchBottom ?? root.cfg_searchBottom
                sidebarLeft: modelData.sidebarLeft ?? root.cfg_sidebarLeft
                checked: choice.value === modelData.value
                onClicked: choice.picked(modelData.value)
            }
        }
    }

    // Kickoff's way: compact switches off in Touch Mode
    component CompactBox: QQC2.CheckBox {
        property bool value
        signal changed(bool value)
        text: i18nc("@option:check", "Compact")
        enabled: !Kirigami.Settings.tabletMode
        checked: value && !Kirigami.Settings.tabletMode
        onToggled: changed(checked)
    }

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group the home view", "Home")
        }
        Choice {
            Kirigami.FormData.label: i18nc("@label", "Sidebar side:")
            compact: root.cfg_favoritesCompact
            value: root.cfg_sidebarLeft
            options: [
                {text: i18nc("@option:radio sidebar position", "Left"), value: true, sidebarLeft: true, columns: root.pair(root.favKind, "side", true)},
                {text: i18nc("@option:radio sidebar position", "Right"), value: false, sidebarLeft: false, columns: root.pair(root.favKind, "side", false)},
            ]
            onPicked: value => root.cfg_sidebarLeft = value
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group", "Favorites")
        }
        Choice {
            Kirigami.FormData.label: i18nc("@label", "Show as:")
            compact: root.cfg_favoritesCompact
            value: root.cfg_favoritesGrid
            options: [
                {text: i18nc("@option:radio show as", "List"), value: false, columns: root.pair("list", "side", root.cfg_sidebarLeft)},
                {text: i18nc("@option:radio show as", "Grid"), value: true, columns: root.pair("grid", "side", root.cfg_sidebarLeft)},
            ]
            onPicked: value => root.cfg_favoritesGrid = value
        }
        CompactBox {
            value: root.cfg_favoritesCompact
            onChanged: value => root.cfg_favoritesCompact = value
        }
        QQC2.CheckBox {
            text: i18nc("@option:check", "Show descriptions")
            enabled: !(root.cfg_favoritesGrid && root.cfg_favoritesCompact)
            checked: root.cfg_favoritesDescriptions
            onToggled: root.cfg_favoritesDescriptions = checked
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("All Programs")
        }
        Choice {
            Kirigami.FormData.label: i18nc("@label", "Style:")
            compact: root.cfg_compactMode
            value: root.cfg_allProgramsStyle
            options: [
                {text: i18nc("@option:radio All Programs style", "Replace"), value: 0, columns: root.pair(root.appsKind, "cats", root.cfg_categoriesLeft)},
                {text: i18nc("@option:radio All Programs style", "Three columns"), value: 1,
                    columns: root.cfg_sidebarLeft ? [{kind: "side", weight: 2}, {kind: "cats", weight: 2}, {kind: root.appsKind, weight: 3}]
                        : [{kind: root.appsKind, weight: 3}, {kind: "cats", weight: 2}, {kind: "side", weight: 2}]},
                {text: i18nc("@option:radio All Programs style", "Tree"), value: 2, columns: root.pair("tree", "side", root.cfg_sidebarLeft)},
            ]
            onPicked: value => root.cfg_allProgramsStyle = value
        }
        Choice {
            Kirigami.FormData.label: i18nc("@label", "Category side:")
            compact: root.cfg_compactMode
            enabled: !root.tree && !root.threeColumns // Three columns: the categories always sit between
            value: root.cfg_categoriesLeft
            options: [
                {text: i18nc("@option:radio category position", "Left"), value: true, columns: root.pair(root.appsKind, "cats", true)},
                {text: i18nc("@option:radio category position", "Right"), value: false, columns: root.pair(root.appsKind, "cats", false)},
            ]
            onPicked: value => root.cfg_categoriesLeft = value
        }
        Choice {
            Kirigami.FormData.label: i18nc("@label", "Show as:")
            compact: root.cfg_compactMode
            enabled: !root.tree
            value: root.cfg_applicationsGrid
            options: [
                {text: i18nc("@option:radio show as", "List"), value: false, columns: root.pair("list", "cats", root.cfg_categoriesLeft)},
                {text: i18nc("@option:radio show as", "Grid"), value: true, columns: root.pair("grid", "cats", root.cfg_categoriesLeft)},
            ]
            onPicked: value => root.cfg_applicationsGrid = value
        }
        CompactBox {
            value: root.cfg_compactMode
            onChanged: value => root.cfg_compactMode = value
        }
        QQC2.CheckBox {
            text: i18nc("@option:check", "Show applications category")
            checked: root.cfg_recentApps
            onToggled: root.cfg_recentApps = checked
        }
        QQC2.CheckBox {
            text: i18nc("@option:check", "Show files category")
            checked: root.cfg_recentFiles
            onToggled: root.cfg_recentFiles = checked
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18nc("@label:listbox", "Order:")
            enabled: root.cfg_recentApps || root.cfg_recentFiles
            model: [i18nc("@item:inlistbox", "Recently used"), i18nc("@item:inlistbox", "Often used")]
            currentIndex: root.cfg_recentOrdering
            onActivated: index => root.cfg_recentOrdering = index
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group", "Search")
        }
        Choice {
            Kirigami.FormData.label: i18nc("@label where the search field is", "Position:")
            enabled: false // not built yet
            compact: root.cfg_favoritesCompact
            value: root.cfg_searchBottom
            options: [
                {text: i18nc("@option:radio search position", "Top"), value: false, searchBottom: false, columns: root.pair(root.favKind, "side", root.cfg_sidebarLeft)},
                {text: i18nc("@option:radio search position", "Bottom"), value: true, searchBottom: true, columns: root.pair(root.favKind, "side", root.cfg_sidebarLeft)},
            ]
            onPicked: value => root.cfg_searchBottom = value
        }
        CompactBox {
            value: root.cfg_searchCompact
            onChanged: value => root.cfg_searchCompact = value
        }
        QQC2.CheckBox {
            text: i18nc("@option:check", "Offer a web search entry")
            checked: root.cfg_webSearchEntry
            onToggled: root.cfg_webSearchEntry = checked
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group", "Window")
        }
        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            QQC2.Button {
                id: resetButton
                icon.name: "view-restore"
                text: i18nc("@action:button", "Reset menu size")
                // takes effect at once, like the pin button: the menu shrinks the next time it opens
                onClicked: Plasmoid.configuration.resetSize = true
            }
            Kirigami.ContextualHelpButton {
                toolTipText: i18nc("@info:whatsthis", "Drag the menu's edges to make it bigger. This button makes it as small as it can be again, the next time it opens.")
            }
        }
    }
}
