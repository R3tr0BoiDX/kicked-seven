/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Templates as T
import org.kde.plasma.plasmoid

// Kicked Seven: favourites on the left, places/shortcuts sidebar on the right.
BasePage {
    id: root
    rightOpensAllPrograms: !kickoff.allPrograms
    paneSwap: !Plasmoid.configuration.sidebarLeft

    // back from All Programs: focus the favourites
    T.StackView.onActivated: if (root.contentAreaItem) root.contentAreaItem.forceActiveFocus()

    sideBarComponent: Sidebar {
        focus: true // needed for Loaders
    }

    // Tree: All Programs replaces only the favourites, the sidebar stays
    contentAreaComponent: kickoff.allPrograms && Plasmoid.configuration.allProgramsStyle === 2 ? tree
        : Plasmoid.configuration.favoritesGrid ? favoritesGrid : favoritesList

    Component {
        id: tree
        AppsTree {}
    }

    // Delete removes the selected favourite
    function removeCurrent(view: Item): void {
        if (view.currentItem) {
            kickoff.rootModel.favoritesModel.removeFavorite(view.currentItem.model.favoriteId);
        }
    }

    Component {
        id: favoritesList
        DropAreaListView {
            id: list
            objectName: "favoritesListView"
            mainContentView: true
            focus: true
            model: kickoff.rootModel.favoritesModel
            delegate: KickoffListDelegate {
                width: ListView.view.availableWidth
                favorite: true
            }
            Keys.onDeletePressed: root.removeCurrent(list)
        }
    }
    Component {
        id: favoritesGrid
        DropAreaGridView {
            id: grid
            objectName: "favoritesGridView"
            focus: true
            model: kickoff.rootModel.favoritesModel
            cellSize: kickoff.favoritesCellSize
            delegate: KickoffGridDelegate {
                width: GridView.view.cellWidth
                compact: kickoff.favoritesCompact
                showDescription: kickoff.favoritesGridDescriptions
                Accessible.role: Accessible.Cell
            }
            Keys.onDeletePressed: root.removeCurrent(grid)
        }
    }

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
        value: root.contentAreaItem
        when: root.T.StackView.status === T.StackView.Active && root.visible
        restoreMode: Binding.RestoreBinding
    }
}
