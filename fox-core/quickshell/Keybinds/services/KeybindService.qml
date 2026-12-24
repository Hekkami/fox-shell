import QtQuick
import Quickshell.Io

QtObject {
    id: root

    property string query: ""
    property var binds: []

    readonly property var results: {
        const q = root.query.trim().toLowerCase();
        return root.binds.filter(b => q === "" || b.description.toLowerCase().includes(q) || b.keys.toLowerCase().includes(q));
    }

    readonly property var keyNames: ({
            "SPACE": "Space",
            "mouse_down": "Scroll down",
            "mouse_up": "Scroll up",
            "mouse:272": "Left drag",
            "mouse:273": "Right drag",
            "XF86AudioRaiseVolume": "Volume up key",
            "XF86AudioLowerVolume": "Volume down key",
            "XF86AudioMute": "Mute key",
            "XF86AudioMicMute": "Mic mute key",
            "XF86MonBrightnessUp": "Brightness up key",
            "XF86MonBrightnessDown": "Brightness down key",
            "XF86AudioNext": "Next key",
            "XF86AudioPrev": "Previous key",
            "XF86AudioPlay": "Play key",
            "XF86AudioPause": "Pause key"
        })

    function combo(bind) {
        const parts = [];
        if (bind.modmask & 64) {
            parts.push("Super");
        }
        if (bind.modmask & 4) {
            parts.push("Ctrl");
        }
        if (bind.modmask & 8) {
            parts.push("Alt");
        }
        if (bind.modmask & 1) {
            parts.push("Shift");
        }

        let key = root.keyNames[bind.key] || bind.key;
        if (bind.description.endsWith("1 to 10")) {
            key = "1 … 0";
        } else if (key.length === 1) {
            key = key.toUpperCase();
        }
        parts.push(key);
        return parts.join(" + ");
    }

    function refresh() {
        query = "";
        reader.running = true;
    }

    function activate(item) {
        return false;
    }

    property Process reader: Process {
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let list = [];
                try {
                    list = JSON.parse(text);
                } catch (e) {
                    console.warn("keybinds: hyprctl did not return JSON:", e);
                }
                root.binds = list.filter(b => b.has_description).map(b => ({
                            description: b.description,
                            keys: root.combo(b)
                        }));
            }
        }
    }
}
