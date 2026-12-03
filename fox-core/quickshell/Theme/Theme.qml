pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property var defaultTheme: ({
            "primary": "#f05653",
            "primary_fg": "#140808",
            "secondary": "#3b1c22",
            "secondary_fg": "#f5e6e4",
            "accent": "#ff8c42",
            "accent_fg": "#140808",
            "muted": "#2b2129",
            "muted_fg": "#9893a6",
            "selection": "#422630",
            "darker_background": "#0f0d12",
            "dark_background": "#16121a",
            "background": "#1d1620",
            "lighter_background": "#2c212e",
            "dark_foreground": "#7a8296",
            "foreground": "#e4e0e8",
            "light_foreground": "#f0ecf5",
            "bright_foreground": "#faf8fc",
            "red": "#f05653",
            "orange": "#ff8c42",
            "yellow": "#ffd24d",
            "green": "#4da67d",
            "cyan": "#4dc9ff",
            "blue": "#5c85c6",
            "magenta": "#c46bb3",
            "brown": "#8c5340",
            "bright_blue": "#7fa8eb",
            "bright_yellow": "#ffe680",
            "bright_green": "#7de8b8",
            "bright_cyan": "#80dfff",
            "bright_magenta": "#e08ee0"
        })

    property var colors: defaultTheme
    property int fontSize: 16
    property string fontFamily: "Inter"
    property string iconFontFamily: "JetBrainsMono Nerd Font"

    FileView {
        path: `${Quickshell.env("HOME")}/.config/fox-themes/generated/quickshell-theme.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.colors = JSON.parse(text());
            } catch (e) {
                root.colors = root.defaultTheme;
            }
        }
    }
}
