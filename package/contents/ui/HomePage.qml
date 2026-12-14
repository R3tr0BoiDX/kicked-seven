/*
    SPDX-FileCopyrightText: 2026 Kickoff Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Templates as T

// Kickoff Seven: favourites on the left, places/shortcuts sidebar on the right.
BasePage {
    id: root
    rightOpensAllPrograms: true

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
