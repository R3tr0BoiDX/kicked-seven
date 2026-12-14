/*
    SPDX-FileCopyrightText: 2026 Kickoff Seven contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtCore
import org.kde.plasma.plasma5support as P5Support

// Kickoff Seven: the sidebar entries, read from ~/.config/kickoff-seven/sidebar.json.
// Each entry: {"label", "icon", and one of "open" (path, ~/path, xdg:NAME or URL),
// "app" (desktop file id, e.g. org.kde.konsole) or "run" (a shell command)}.
QtObject {
    id: root

    readonly property var defaults: [
        [
            {label: i18n("Home"), icon: "user-home", open: "xdg:HOME"},
            {label: i18n("Desktop"), icon: "user-desktop", open: "xdg:DESKTOP"},
            {label: i18n("Documents"), icon: "folder-documents", open: "xdg:DOCUMENTS"},
            {label: i18n("Downloads"), icon: "folder-download", open: "xdg:DOWNLOAD"},
            {label: i18n("Pictures"), icon: "folder-pictures", open: "xdg:PICTURES"},
            {label: "Projekte", icon: "folder-development", open: "~/Projekte"},
            {label: "Claude", icon: "folder", open: "~/Claude"},
        ],
        [
            {label: i18n("Computer"), icon: "computer", open: "/"},
            {label: i18n("Network"), icon: "folder-network", run: "dolphin remote:/"},
            {label: i18n("System Settings"), icon: "preferences-system", app: "systemsettings"},
            {label: i18n("Printers"), icon: "printer", app: "kcm_printer_manager"},
        ],
        [
            {label: i18n("Discover"), icon: "plasmadiscover", app: "org.kde.discover"},
            {label: i18n("Konsole"), icon: "utilities-terminal", app: "org.kde.konsole"},
        ],
    ]

    property var groups: defaults

    readonly property string dir: localPath(StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)) + "/kickoff-seven"
    readonly property string file: dir + "/sidebar.json"
    readonly property string home: localPath(StandardPaths.writableLocation(StandardPaths.HomeLocation))

    // Re-read the file; creates it with the defaults when it is missing.
    function reload(): void {
        exec("cat " + quote(file), output => {
            if (output.exitCode !== 0) {
                const json = JSON.stringify({groups: defaults}, null, 2) + "\n";
                exec("mkdir -p " + quote(dir) + " && printf %s " + quote(Qt.btoa(json)) + " | base64 -d > " + quote(file), () => {});
                groups = defaults;
                return;
            }
            groups = parse(output.stdout);
        });
    }

    function parse(text: string): var {
        try {
            const groups = JSON.parse(text).groups;
            const ok = Array.isArray(groups) && groups.every(g => Array.isArray(g)
                && g.every(e => e && typeof e.label === "string" && (e.open || e.app || e.run)));
            if (ok) {
                return groups;
            }
            console.warn("kickoff-seven:", file, "has an unexpected shape, using the defaults");
        } catch (e) {
            console.warn("kickoff-seven:", file, "is not valid JSON, using the defaults:", e);
        }
        return defaults;
    }

    function activate(entry: var): void {
        if (entry.app) {
            exec("kstart --application " + quote(entry.app), () => {});
        } else if (entry.run) {
            exec("setsid -f sh -c " + quote(entry.run), () => {});
        } else if (entry.open) {
            Qt.openUrlExternally(resolve(entry.open));
        }
    }

    function openFile(): void {
        Qt.openUrlExternally("file://" + file);
    }

    // "xdg:DOCUMENTS", "~/Projekte", "/" or a URL -> URL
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
            return "file://" + home + target.slice(1);
        }
        if (target.startsWith("/")) {
            return "file://" + target;
        }
        return target;
    }

    function localPath(url: var): string {
        return decodeURIComponent(url.toString().replace(/^file:\/\//, ""));
    }

    function quote(s: string): string {
        return "'" + s.replace(/'/g, "'\\''") + "'";
    }

    // Runs a shell command; callback gets {exitCode, stdout}.
    property var pending: ({})
    function exec(command: string, callback: var): void {
        pending[command] = callback;
        runner.connectSource(command);
    }

    readonly property P5Support.DataSource runner: P5Support.DataSource {
        engine: "executable"
        onNewData: (source, data) => {
            const callback = root.pending[source];
            delete root.pending[source];
            disconnectSource(source);
            if (callback) {
                callback({exitCode: data["exit code"], stdout: data.stdout});
            }
        }
    }
}
