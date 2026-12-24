import QtQuick
import Quickshell
import Quickshell.Io
import "./Bar"
import "./Launcher"
import "./PowerMenu"
import "./LockScreen"
import "./Notification"
import "./Clipboard"
import "./Osd"
import "./Keybinds"

ShellRoot {
    Bar {}

    Launcher {
        id: appLauncher
        open: false
    }

    PowerMenu {
        id: powerMenu
        open: false
    }

    LockScreen {
        id: lockScreen
    }

    Notification {
        id: notifications
    }

    Clipboard {
        id: clipboard
        open: false
    }

    Osd {
        id: osd
    }

    Keybinds {
        id: keybinds
        open: false
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            appLauncher.open = !appLauncher.open;
        }

        function open(): void {
            appLauncher.open = true;
        }

        function close(): void {
            appLauncher.open = false;
        }
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            powerMenu.open = !powerMenu.open;
        }

        function open(): void {
            powerMenu.open = true;
        }

        function close(): void {
            powerMenu.open = false;
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            lockScreen.lock();
        }
    }

    IpcHandler {
        target: "notifications"

        function dismissAll(): void {
            notifications.dismissAll();
        }
    }

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            clipboard.open = !clipboard.open;
        }

        function open(): void {
            clipboard.open = true;
        }

        function close(): void {
            clipboard.open = false;
        }
    }

    IpcHandler {
        target: "osd"

        function display(kind: string, value: real, muted: bool): void {
            osd.show(kind, value, muted);
        }
    }

    IpcHandler {
        target: "keybinds"

        function toggle(): void {
            keybinds.open = !keybinds.open;
        }

        function open(): void {
            keybinds.open = true;
        }

        function close(): void {
            keybinds.open = false;
        }
    }
}
