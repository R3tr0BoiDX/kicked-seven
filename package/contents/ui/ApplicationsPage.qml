/*
 * SPDX-FileCopyrightText: 2021 Noah Davis <noahadvs@gmail.com>
 * SPDX-FileCopyrightText: 2026 Kicked Seven contributors
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models
import QtQuick.Templates as T
import org.kde.plasma.private.kicker as Kicker
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.extras as PlasmaExtras

BasePage {
    id: root
    // Three columns: the home sidebar stays outermost on its side, the categories sit between
    readonly property bool threeColumns: Plasmoid.configuration.allProgramsStyle === 1
    paneSwap: threeColumns ? !Plasmoid.configuration.sidebarLeft : !Plasmoid.configuration.categoriesLeft
    extraComponent: threeColumns ? sidebarComponent : null
    Component {
        id: sidebarComponent
        Sidebar {}
    }

    sideBarComponent: KickoffListView {
        id: sideBar
        focus: true // needed for Loaders
        isSidebar: true
        // needed otherwise app displayed at top-level will show a first character as group.
        section.property: ""
        // Kicked Seven: rootModel puts the recent categories before All Applications; show them after it
        model: DelegateModel {
            id: categories
            model: kickoff.rootModel
            function reorder(): void {
                for (let i = 0; i < items.count; i++) {
                    if (kickoff.rootModel.modelForRow(items.get(i).model.index)?.description === "KICKER_ALL_MODEL") {
                        if (i > 0) {
                            items.move(i, 0);
                        }
                        return;
                    }
                }
            }
            Component.onCompleted: reorder()
            onCountChanged: reorder()
            readonly property Connections refreshed: Connections {
                target: kickoff.rootModel
                function onRefreshed() { categories.reorder(); }
            }
        }
        // set on the view, which hands it to the DelegateModel (a delegate set on the DelegateModel gets replaced)
        delegate: KickoffListDelegate {
            id: sideBarDelegate
            width: sideBar.view.availableWidth
            isCategoryListItem: true
            viewIndex: DelegateModel.itemsIndex
            shownDecoration: kickoff.recentIcon(index) || decoration
            background: PlasmaExtras.Highlight {
                // I have to do this for it to actually fill the item for some reason
                anchors.fill: parent
                active: false
                hovered: sideBarDelegate.mouseArea.containsMouse
                visible: !Plasmoid.configuration.switchCategoryOnHover
                    && !sideBarDelegate.isSeparator && !sideBarDelegate.ListView.isCurrentItem
                    && hovered
            }
        }
        // the rootModel row of the category shown at index
        function sourceRow(index: int): int {
            return index >= 0 && index < categories.items.count ? categories.items.get(index).model.index : 0;
        }
    }

    contentAreaComponent: VerticalStackView {
        id: stackView

        popEnter: Transition {
            NumberAnimation {
                property: "x"
                from: 0.5 * root.width
                to: 0
                duration: Kirigami.Units.longDuration
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: Kirigami.Units.longDuration
                easing.type: Easing.OutCubic
            }
        }

        pushEnter: Transition {
            NumberAnimation {
                property: "x"
                from: 0.5 * -root.width
                to: 0
                duration: Kirigami.Units.longDuration
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: Kirigami.Units.longDuration
                easing.type: Easing.OutCubic
            }
        }

        readonly property string preferredFavoritesViewObjectName: Plasmoid.configuration.favoritesGrid ? "favoritesGridView" : "favoritesListView"
        readonly property Component preferredFavoritesViewComponent: Plasmoid.configuration.favoritesGrid ? favoritesGridViewComponent : favoritesListViewComponent
        readonly property string preferredAllAppsViewObjectName: Plasmoid.configuration.applicationsGrid ? "listOfGridsView" : "applicationsListView"
        readonly property Component preferredAllAppsViewComponent: Plasmoid.configuration.applicationsGrid ? listOfGridsViewComponent : applicationsListViewComponent

        readonly property string preferredAppsViewObjectName: Plasmoid.configuration.applicationsGrid ? "applicationsGridView" : "applicationsListView"
        readonly property Component preferredAppsViewComponent: Plasmoid.configuration.applicationsGrid ? applicationsGridViewComponent : applicationsListViewComponent
        // NOTE: The 0 index modelForRow isn't supposed to be used. That's just how it works.
        // But to trigger model data update, set initial value to 0
        property int appsModelRow: kickoff.allAppsRow()
        readonly property bool allApps: appsModel?.description === "KICKER_ALL_MODEL"
        readonly property var appsModel: kickoff.rootModel.modelForRow(appsModelRow) // an AppsModel, or a RecentUsageModel for the recent categories
        Connections {
            target: kickoff.rootModel
            function onRefreshed() { // recalculate appsModel binding on rootModel refresh;
                stackView.appsModelRowChanged() // modelForRow does not create dependency
            }
        }
        focus: true
        // Kicked Seven: row 0 is "All Applications" (no favourites row); a grid of letter sections there, a plain grid elsewhere
        initialItem: preferredAllAppsViewComponent
        function showRow(row: int): void {
            appsModelRow = row;
            if (depth > 1) {
                pop(); // leave the A-Z section view
            }
            const name = allApps ? preferredAllAppsViewObjectName : preferredAppsViewObjectName;
            if (currentItem.objectName !== name) {
                replace(allApps ? preferredAllAppsViewComponent : preferredAppsViewComponent, {}, T.StackView.Immediate);
            }
        }

        function showSectionView(sectionName: string, parentView: KickoffListView): void {
            stackView.push(applicationsSectionViewComponent, {
                currentSection: sectionName,
                parentView,
            });
        }

        Component {
            id: favoritesListViewComponent
            DropAreaListView {
                id: favoritesListView
                objectName: "favoritesListView"
                mainContentView: true
                focus: true
                model: kickoff.rootModel.favoritesModel
            }
        }

        Component {
            id: favoritesGridViewComponent
            DropAreaGridView {
                id: favoritesGridView
                objectName: "favoritesGridView"
                focus: true
                model: kickoff.rootModel.favoritesModel
            }
        }

        Component {
            id: applicationsListViewComponent

            KickoffListView {
                id: applicationsListView
                objectName: "applicationsListView"
                mainContentView: true
                model: stackView.appsModel
                // we want to semantically switch between group and "", disabling grouping, workaround for QTBUG-121797
                section.property: model && model.description === "KICKER_ALL_MODEL" ? "group" : "_unset"
                section.criteria: ViewSection.FirstCharacter
                hasSectionView: stackView.allApps

                onShowSectionViewRequested: sectionName => {
                    stackView.showSectionView(sectionName, this);
                }
            }
        }

        Component {
            id: applicationsSectionViewComponent

            SectionView {
                id: sectionView
                model: stackView.appsModel.sections

                onHideSectionViewRequested: index => {
                    stackView.pop();
                    stackView.currentItem.view.positionViewAtIndex(index, ListView.Beginning);
                    stackView.currentItem.currentIndex = index;
                }
            }
        }

        Component {
            id: applicationsGridViewComponent
            KickoffGridView {
                id: applicationsGridView
                objectName: "applicationsGridView"
                model: stackView.appsModel
                cellSize: kickoff.applicationsCellSize
                delegate: KickoffGridDelegate {
                    width: GridView.view.cellWidth
                    compact: kickoff.applicationsCompact
                    Accessible.role: Accessible.Cell
                }
            }
        }

        Component {
            id: listOfGridsViewComponent

            ListOfGridsView {
                id: listOfGridsView
                objectName: "listOfGridsView"
                mainContentView: true
                gridModel: stackView.appsModel

                onShowSectionViewRequested: sectionName => {
                    stackView.showSectionView(sectionName, this);
                }
            }
        }

        Connections {
            target: root.sideBarItem
            function onCurrentIndexChanged() {
                stackView.showRow(root.sideBarItem.sourceRow(root.sideBarItem.currentIndex))
            }
        }
        Connections {
            target: kickoff
            function onExpandedChanged() {
                if (!kickoff.expanded && kickoff.contentArea.currentItem) {
                    kickoff.contentArea.currentItem.forceActiveFocus()
                }
            }
        }
    }
    // Kicked Seven: opening All Programs focuses the categories (keyboard: Right from favourites)
    T.StackView.onActivated: if (root.sideBarItem) root.sideBarItem.forceActiveFocus()

    // NormalPage doesn't get destroyed when deactivated, so the binding uses
    // StackView.status and visible. This way the bindings are reset when
    // NormalPage is Activated again.
    Binding {
        target: kickoff
        property: "page"
        value: root
        when: root.T.StackView.status === T.StackView.Active && root.visible
        restoreMode: Binding.RestoreBinding
    }
    Binding {
        target: kickoff
        property: "sideBar"
        value: root.sideBarItem
        when: root.T.StackView.status === T.StackView.Active && root.visible
        restoreMode: Binding.RestoreBinding
    }
    Binding {
        target: kickoff
        property: "contentArea"
        value: root.contentAreaItem.currentItem // NOT just root.contentAreaItem
        when: root.T.StackView.status === T.StackView.Active && root.visible
        restoreMode: Binding.RestoreBinding
    }
}
