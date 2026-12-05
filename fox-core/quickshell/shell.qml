import QtQuick
import Quickshell
import Quickshell.Io
import "./Bar"
import "./Launcher"

ShellRoot {
    Bar {}

    Launcher {
        id: appLauncher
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
}
