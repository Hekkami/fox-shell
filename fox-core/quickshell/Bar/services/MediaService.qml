import QtQuick
import Quickshell.Io

Item {
    id: root

    property bool hasPlayer: false
    // "Playing" | "Paused" | "Stopped" | ""
    property string playbackStatus: ""
    property string playerName: ""
    property string title: ""
    property string artist: ""
    property bool busy: false
    property string lastError: ""

    readonly property bool isPlaying: playbackStatus === "Playing"

    function refresh(): void {
        if (!statusProc.running) {
            statusProc.running = true;
        }
    }

    function playPause(): void {
        if (busy || !hasPlayer)
            return;
        busy = true;
        lastError = "";
        actionProc.command = ["playerctl", "play-pause"];
        actionProc.running = true;
    }

    function nextTrack(): void {
        if (busy || !hasPlayer)
            return;
        busy = true;
        lastError = "";
        actionProc.command = ["playerctl", "next"];
        actionProc.running = true;
    }

    function previousTrack(): void {
        if (busy || !hasPlayer)
            return;
        busy = true;
        lastError = "";
        actionProc.command = ["playerctl", "previous"];
        actionProc.running = true;
    }

    function _cleanPlayerName(raw: string): string {
        if (!raw)
            return "";
        let cleaned = raw.trim();
        cleaned = cleaned.replace(/^org\.mpris\.MediaPlayer2\./i, "");
        cleaned = cleaned.replace(/\.instance.*$/i, "");
        cleaned = cleaned.replace(/\.[0-9]+$/, "");
        if (!cleaned)
            return raw.trim();
        return cleaned.charAt(0).toUpperCase() + cleaned.slice(1);
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: statusProc
        command: ["sh", "-c", "p=$(playerctl -l 2>/dev/null | head -n1); " + "st=$(playerctl status 2>/dev/null); " + "if [ -z \"$p\" ] && [ -z \"$st\" ]; then echo 'NO_PLAYER'; exit 0; fi; " + "echo \"PLAYER:${p:-Player}\"; " + "echo \"STATUS:${st:-Stopped}\"; " + "printf 'ARTIST:%s\\n' \"$(playerctl metadata xesam:artist 2>/dev/null | head -n1)\"; " + "printf 'TITLE:%s\\n' \"$(playerctl metadata xesam:title 2>/dev/null | head -n1)\""]
        property bool foundPlayer: false
        property string foundStatus: ""
        property string foundPlayerName: ""
        property string foundArtist: ""
        property string foundTitle: ""

        onRunningChanged: {
            if (running) {
                foundPlayer = false;
                foundStatus = "";
                foundPlayerName = "";
                foundArtist = "";
                foundTitle = "";
            }
        }

        stdout: SplitParser {
            onRead: function (line) {
                const clean = line.trim();
                if (clean === "NO_PLAYER") {
                    statusProc.foundPlayer = false;
                    return;
                }
                statusProc.foundPlayer = true;
                if (clean.startsWith("PLAYER:")) {
                    statusProc.foundPlayerName = clean.slice(7).trim();
                } else if (clean.startsWith("STATUS:")) {
                    statusProc.foundStatus = clean.slice(7).trim();
                } else if (clean.startsWith("ARTIST:")) {
                    statusProc.foundArtist = clean.slice(7).trim();
                } else if (clean.startsWith("TITLE:")) {
                    statusProc.foundTitle = clean.slice(6).trim();
                }
            }
        }

        onExited: function () {
            root.hasPlayer = Boolean(foundPlayer);
            root.playbackStatus = foundPlayer ? String(foundStatus || "Stopped") : "";
            root.playerName = foundPlayer ? root._cleanPlayerName(foundPlayerName) : "";
            root.artist = foundPlayer ? String(foundArtist || "") : "";
            root.title = foundPlayer ? String(foundTitle || "") : "";
        }
    }

    Process {
        id: actionProc
        stderr: SplitParser {
            onRead: function (line) {
                if (line.trim() !== "")
                    root.lastError = line.trim();
            }
        }
        onExited: function (exitCode) {
            root.busy = false;
            if (exitCode !== 0 && root.lastError === "") {
                root.lastError = "Failed to control playback";
            }
            root.refresh();
        }
    }
}
