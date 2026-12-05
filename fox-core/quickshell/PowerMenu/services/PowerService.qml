import QtQuick
import Quickshell.Io

Item {
    id: root

    function run(cmd) {
        proc.command = ["sh", "-c", cmd];
        proc.running = true;
    }

    // TODO: update command once lock screen module is implemented
    function lock() {
        run("loginctl lock-session");
    }
    function logout() {
        run("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'");
    }
    function suspend() {
        run("systemctl suspend");
    }
    function reboot() {
        run("systemctl reboot");
    }
    function shutdown() {
        run("systemctl poweroff");
    }

    Process {
        id: proc
    }
}
