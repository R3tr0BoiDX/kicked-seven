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
    rightOpensAllPrograms: true
    paneSwap: !Plasmoid.configuration.sidebarLeft

    // back from All Programs: focus the favourites
    T.StackView.onActivated: if (root.contentAreaItem) root.contentAreaItem.forceActiveFocus()

    sideBarComponent: Sidebar {
        focus: true // needed for Loaders
    }

    contentAreaComponent: DropAreaListView {
        objectName: "favoritesListView"
        mainContentView: true
        focus: true
        model: kickoff.rootModel.favoritesModel
        delegate: KickoffListDelegate {
            width: view.availableWidth
            favorite: true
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
