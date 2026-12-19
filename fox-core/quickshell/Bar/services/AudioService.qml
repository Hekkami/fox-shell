// Service managing output/input volume, mute states, active devices, and
// device switching via pactl (PipeWire / PulseAudio).
import QtQuick
import Quickshell.Io

Item {
    id: root

    property int outputVolume: 0
    property bool outputMuted: false
    property string defaultSink: ""
    property var sinks: []

    property int inputVolume: 0
    property bool inputMuted: false
    property string defaultSource: ""
    property var sources: []

    property bool busy: false
    property string lastError: ""

    function refresh(): void {
        if (!statusProc.running) {
            statusProc.running = true;
        }
    }

    function setOutputVolume(pct: int): void {
        const clamped = Math.max(0, Math.min(100, Math.round(pct)));
        root.outputVolume = clamped;
        _runAction(["pactl", "set-sink-volume", "@DEFAULT_SINK@", `${clamped}%`]);
    }

    function toggleOutputMute(): void {
        root.outputMuted = !root.outputMuted;
        _runAction(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"]);
    }

    function selectSink(sinkName: string): void {
        if (!sinkName)
            return;
        root.defaultSink = sinkName;
        _runAction(["pactl", "set-default-sink", sinkName]);
    }

    function setInputVolume(pct: int): void {
        const clamped = Math.max(0, Math.min(100, Math.round(pct)));
        root.inputVolume = clamped;
        _runAction(["pactl", "set-source-volume", "@DEFAULT_SOURCE@", `${clamped}%`]);
    }

    function toggleInputMute(): void {
        root.inputMuted = !root.inputMuted;
        _runAction(["pactl", "set-source-mute", "@DEFAULT_SOURCE@", "toggle"]);
    }

    function selectSource(sourceName: string): void {
        if (!sourceName)
            return;
        root.defaultSource = sourceName;
        _runAction(["pactl", "set-default-source", sourceName]);
    }

    function _runAction(cmd: var): void {
        if (actionProc.running)
            return;
        root.busy = true;
        root.lastError = "";
        actionProc.command = cmd;
        actionProc.running = true;
    }

    function _parsePct(raw: string): int {
        const match = raw.match(/([0-9]{1,3})%/);
        if (!match)
            return 0;
        return Math.max(0, Math.min(100, parseInt(match[1], 10)));
    }

    function _parseDevices(rawText: string, activeName: string, fallbackPrefix: string): var {
        const result = [];
        if (!rawText || rawText.trim() === "")
            return result;

        const blocks = rawText.split(/\n(?=(?:Sink|Source) #)/);
        for (let i = 0; i < blocks.length; i++) {
            const block = blocks[i].trim();
            if (!block)
                continue;

            const nameMatch = block.match(/^\s*Name:\s*(.+)$/m);
            const descMatch = block.match(/^\s*Description:\s*(.+)$/m);
            const name = nameMatch ? nameMatch[1].trim() : "";
            if (!name)
                continue;

            const desc = descMatch ? descMatch[1].trim() : name;
            result.push({
                "name": name,
                "label": desc || `${fallbackPrefix} ${i + 1}`,
                "active": activeName !== "" && name === activeName
            });
        }
        return result;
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
        command: ["sh", "-c", "def_sink=$(pactl get-default-sink 2>/dev/null | tr -d '\\n'); " + "def_src=$(pactl get-default-source 2>/dev/null | tr -d '\\n'); " + "out_vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | head -n1); " + "out_mute=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null); " + "in_vol=$(pactl get-source-volume @DEFAULT_SOURCE@ 2>/dev/null | head -n1); " + "in_mute=$(pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null); " + "printf 'DEFSINK:%s\\n' \"$def_sink\"; " + "printf 'DEFSRC:%s\\n' \"$def_src\"; " + "printf 'OUTVOL:%s\\n' \"$out_vol\"; " + "printf 'OUTMUTE:%s\\n' \"$out_mute\"; " + "printf 'INVOL:%s\\n' \"$in_vol\"; " + "printf 'INMUTE:%s\\n' \"$in_mute\"; " + "echo '===SINKS==='; " + "pactl list sinks 2>/dev/null; " + "echo '===SOURCES==='; " + "pactl list sources 2>/dev/null"]

        property string bufferText: ""

        onRunningChanged: {
            if (running) {
                bufferText = "";
            }
        }

        stdout: SplitParser {
            onRead: function (line) {
                statusProc.bufferText += line + "\n";
            }
        }

        onExited: function () {
            const text = statusProc.bufferText;
            const sinksMarker = "===SINKS===\n";
            const sourcesMarker = "===SOURCES===\n";

            const sIdx = text.indexOf(sinksMarker);
            const srcIdx = text.indexOf(sourcesMarker);

            const headerPart = sIdx >= 0 ? text.slice(0, sIdx) : text;
            const sinksPart = (sIdx >= 0 && srcIdx > sIdx) ? text.slice(sIdx + sinksMarker.length, srcIdx) : "";
            const sourcesPart = srcIdx >= 0 ? text.slice(srcIdx + sourcesMarker.length) : "";

            let nextDefSink = "";
            let nextDefSrc = "";
            let nextOutVol = root.outputVolume;
            let nextOutMute = root.outputMuted;
            let nextInVol = root.inputVolume;
            let nextInMute = root.inputMuted;

            const lines = headerPart.split("\n");
            for (let i = 0; i < lines.length; i++) {
                const l = lines[i].trim();
                if (l.startsWith("DEFSINK:"))
                    nextDefSink = l.slice(8).trim();
                else if (l.startsWith("DEFSRC:"))
                    nextDefSrc = l.slice(7).trim();
                else if (l.startsWith("OUTVOL:"))
                    nextOutVol = root._parsePct(l.slice(7));
                else if (l.startsWith("OUTMUTE:"))
                    nextOutMute = l.slice(8).toLowerCase().indexOf("yes") >= 0;
                else if (l.startsWith("INVOL:"))
                    nextInVol = root._parsePct(l.slice(6));
                else if (l.startsWith("INMUTE:"))
                    nextInMute = l.slice(7).toLowerCase().indexOf("yes") >= 0;
            }

            root.defaultSink = nextDefSink;
            root.defaultSource = nextDefSrc;
            root.outputVolume = nextOutVol;
            root.outputMuted = nextOutMute;
            root.inputVolume = nextInVol;
            root.inputMuted = nextInMute;
            root.sinks = root._parseDevices(sinksPart, nextDefSink, "Output");
            root.sources = root._parseDevices(sourcesPart, nextDefSrc, "Input");
        }
    }

    Process {
        id: actionProc
        stderr: SplitParser {
            onRead: function (line) {
                if (line.trim() !== "") {
                    root.lastError = line.trim();
                }
            }
        }
        onExited: function (exitCode) {
            root.busy = false;
            if (exitCode !== 0 && root.lastError === "") {
                root.lastError = "Audio command failed";
            }
            root.refresh();
        }
    }
}
