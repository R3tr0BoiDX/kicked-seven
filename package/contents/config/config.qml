/*
    SPDX-FileCopyrightText: 2013 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.plasma.configuration as PlasmaConfig

PlasmaConfig.ConfigModel {
    PlasmaConfig.ConfigCategory {
        name: i18nc("@title:group for configuration dialog page", "General") // qmllint disable unqualified
        icon: "preferences-desktop-plasma"
        source: "ConfigGeneral.qml"
    }
    PlasmaConfig.ConfigCategory {
        name: i18nc("@title:group for configuration dialog page", "Layout") // qmllint disable unqualified
        icon: "view-split-left-right"
        source: "ConfigLayout.qml"
    }
    PlasmaConfig.ConfigCategory {
        name: i18nc("@title:group for configuration dialog page", "Sidebar") // qmllint disable unqualified
        icon: "sidebar-expand-right"
        source: "ConfigSidebar.qml"
    }
    PlasmaConfig.ConfigCategory {
        name: i18nc("@title:group for configuration dialog page", "Power") // qmllint disable unqualified
        icon: "system-shutdown"
        source: "ConfigPower.qml"
    }
}
