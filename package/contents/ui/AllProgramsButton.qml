/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PC3

// "All Programs" / "Back": in StarkFooter, or under the favourites or apps (BasePage) with search at the bottom
PC3.ToolButton {
    text: kickoff.allPrograms ? i18n("Back") : i18n("All Programs")
    icon.name: kickoff.allPrograms ? "go-previous" : "go-next"
    onClicked: kickoff.allPrograms = !kickoff.allPrograms
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
}
