/*
    SPDX-FileCopyrightText: 2026 Kicked Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

// Kicked Seven: the sidebar entries, a flat JSON list in the "sidebar" config key.
// Each entry is {"label", "icon", one of "open" (path, ~/path, xdg:NAME or URL) or "run" (a shell command),
// optional "visible": false} or {"separator": true}. An empty key means the defaults below.
QtObject {
    id: root

    // Every entry the settings page offers under "Add preset"; the defaults are picked from these.
    // Generic on purpose: the Windows 7 start menu's right column, adapted to Plasma.
    readonly property var presets: ({
        home: {label: i18n("Home"), icon: "user-home", open: "xdg:HOME"},
        desktop: {label: i18n("Desktop"), icon: "user-desktop", open: "xdg:DESKTOP"},
        documents: {label: i18n("Documents"), icon: "folder-documents", open: "xdg:DOCUMENTS"},
        downloads: {label: i18n("Downloads"), icon: "folder-download", open: "xdg:DOWNLOAD"},
        music: {label: i18n("Music"), icon: "folder-music", open: "xdg:MUSIC"},
        pictures: {label: i18n("Pictures"), icon: "folder-pictures", open: "xdg:PICTURES"},
        videos: {label: i18n("Videos"), icon: "folder-videos", open: "xdg:VIDEOS"},
        recent: {label: i18n("Recent Files"), icon: "document-open-recent", run: "dolphin recentlyused:/files"},
        trash: {label: i18n("Trash"), icon: "user-trash", run: "dolphin trash:/"},
        computer: {label: i18n("Computer"), icon: "computer", open: "/"},
        network: {label: i18n("Network"), icon: "folder-network", run: "dolphin remote:/"},
        settings: {label: i18n("System Settings"), icon: "preferences-system", run: "systemsettings"},
        printers: {label: i18n("Printers"), icon: "printer", run: "systemsettings kcm_printer_manager"},
        defaultApps: {label: i18n("Default Applications"), icon: "preferences-desktop-default-applications", run: "systemsettings kcm_componentchooser"},
        software: {label: i18n("Discover"), icon: "plasmadiscover", run: "plasma-discover"},
        terminal: {label: i18n("Terminal"), icon: "utilities-terminal", run: "konsole"},
        systemMonitor: {label: i18n("System Monitor"), icon: "utilities-system-monitor", run: "plasma-systemmonitor"},
        help: {label: i18n("Help"), icon: "help-browser", run: "khelpcenter"},
        runCommand: {label: i18n("Run Command…"), icon: "system-run", run: "krunner"},
    })

    readonly property var defaults: ["home", "documents", "pictures", "music", "downloads", "-",
        "computer", "network", "-", "settings", "printers", "defaultApps"]
        .map(key => key === "-" ? {separator: true} : presets[key])

    // what the menu shows: the configured list, hidden entries and doubled separators left out
    readonly property var entries: {
        const shown = parse(Plasmoid.configuration.sidebar).filter(e => e.visible !== false)
            .reduce((out, e) => e.separator && (out.length === 0 || out[out.length - 1].separator) ? out : out.concat([e]), []);
        return shown.length > 0 && shown[shown.length - 1].separator ? shown.slice(0, -1) : shown;
    }

    // The configured list, or the defaults when the text is empty or broken.
    function parse(text: string): var {
        if (text.trim() === "") {
            return defaults;
        }
        try {
            return check(text);
        } catch (e) {
            console.warn("kicked-seven: the sidebar setting is broken, using the defaults:", e.message);
            return defaults;
        }
    }

    // The entries in text; throws an Error with a readable message when text isn't a valid sidebar.
    function check(text: string): var {
        const list = JSON.parse(text);
        if (!Array.isArray(list)) {
            throw new Error(i18n("The sidebar must be a JSON list of entries."));
        }
        list.forEach((e, i) => {
            const ok = e && typeof e === "object" && (e.separator === true
                || (typeof e.label === "string" && (typeof e.open === "string" || typeof e.run === "string")));
            if (!ok) {
                throw new Error(i18n("Entry %1 needs a \"label\" and either \"open\" or \"run\", or \"separator\": true.", i + 1));
            }
        });
        return list;
    }

    function activate(entry: var): void {
        if (entry.run) {
            // detached, and not on the engine's pipes: it closes them at once, and a later write would kill the app
            runner.connectSource("setsid -f sh -c " + quote(entry.run) + " </dev/null >/dev/null 2>&1");
        } else if (entry.open) {
            Qt.openUrlExternally(resolve(entry.open));
        }
    }

    // "xdg:DOCUMENTS", "~/Projects", "/" or a URL -> URL
    function resolve(target: string): string {
        const xdg = {
            HOME: StandardPaths.HomeLocation, DESKTOP: StandardPaths.DesktopLocation,
            DOCUMENTS: StandardPaths.DocumentsLocation, DOWNLOAD: StandardPaths.DownloadLocation,
            PICTURES: StandardPaths.PicturesLocation, MUSIC: StandardPaths.MusicLocation,
            VIDEOS: StandardPaths.MoviesLocation,
        };
        if (target.startsWith("xdg:") && target.slice(4) in xdg) {
            return StandardPaths.writableLocation(xdg[target.slice(4)]).toString();
        }
        if (target === "~" || target.startsWith("~/")) {
            return StandardPaths.writableLocation(StandardPaths.HomeLocation) + target.slice(1);
        }
        if (target.startsWith("/")) {
            return "file://" + target;
        }
        return target;
    }

    function quote(s: string): string {
        return "'" + s.replace(/\x27/g, "'\\''") + "'";
    }

    readonly property P5Support.DataSource runner: P5Support.DataSource {
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }
}
