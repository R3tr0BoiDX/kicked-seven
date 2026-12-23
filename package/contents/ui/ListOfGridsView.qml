/*
    SPDX-FileCopyrightText: 2022 Tanbir Jishan <tantalising007@gmail.com>
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.private.kicker as Kicker

KickoffListView {
    id: root

    required property Kicker.AppsModel gridModel

    function focusLast(): void { // the last app of the last letter
        currentIndex = count - 1
        currentItem?.focusLast()
    }

    highlight: null // highlight off since it otherwise highlights a whole section
    model: gridModel?.sections ?? null // avoid error while page is switched
    section.property: "section"
    delegate: ListOfGridsViewDelegate {
        id: delegate

        required property int index
        required property string section

        width: root.width

        isCurrentSectionGrid: ListView.isCurrentItem
        isSearchFieldActive: kickoff.contentArea === root && (kickoff.searchField?.activeFocus ?? false)
        parentView: ListView.view
        gridIndex: index

        model: KItemModels.KSortFilterProxyModel {
            id: sectionModel

            sourceModel: root.gridModel
            filterString: delegate.section
            filterRoleName: "group"

            function trigger(row, actionId, argument) {
                const filteredIndex = sectionModel.index(row, 0)
                const sourceIndex = sectionModel.mapToSource(filteredIndex)
                root.gridModel.trigger(sourceIndex.row, actionId, argument)
            }
        }
        onShowSectionView: sectionName => {
            root.showSectionViewRequested(sectionName)
        }
    }
}
