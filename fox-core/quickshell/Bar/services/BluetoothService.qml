import QtQuick
import Quickshell.Io

Item {
    id: root

    property bool bluetoothEnabled: false
    property bool busy: false
    property bool scanning: false
    property string activeDevice: ""
    property string lastError: ""

    property string pendingMac: ""
    property string pendingAction: ""
    property bool _refreshAfterAction: false

    property var devices: []
    property var _btBuffer: []

    function refresh(): void {
        if (!statusProc.running) {
            statusProc.running = true;
        }
    }

    function scanDevices(): void {
        if (!bluetoothEnabled) {
            devices = [];
            return;
        }
        if (discoverProc.running || listProc.running) {
            return;
        }
        lastError = "";
        scanning = true;
        _btBuffer = [];
        discoverProc.running = true;
    }

    function refreshDeviceListOnly(): void {
        if (!bluetoothEnabled) {
            devices = [];
            _clearPendingAction();
            busy = false;
            return;
        }
        if (listProc.running) {
            return;
        }
        _btBuffer = [];
        listProc.running = true;
    }

    function toggleRadio(): void {
        if (busy) {
            return;
        }
        busy = true;
        lastError = "";
        toggleProc.command = ["bluetoothctl", "--", "power", bluetoothEnabled ? "off" : "on"];
        toggleProc.running = true;
    }

    function toggleDeviceConnection(mac: string, currentlyConnected: bool): void {
        if (busy || !mac) {
            return;
        }
        const action = currentlyConnected ? "disconnect" : "connect";
        _startDeviceAction(mac, action, ["bluetoothctl", "--", action, mac]);
    }

    function pairDevice(mac: string): void {
        if (busy || !mac) {
            return;
        }
        const cmd = ["sh", "-c", "bluetoothctl -- pair \"" + mac + "\" && bluetoothctl -- trust \"" + mac + "\" && bluetoothctl -- connect \"" + mac + "\""];
        _startDeviceAction(mac, "pair", cmd);
    }

    function removeDevice(mac: string): void {
        if (busy || !mac) {
            return;
        }
        _startDeviceAction(mac, "remove", ["bluetoothctl", "--", "remove", mac]);
    }

    function _actionLabel(action: string): string {
        if (action === "pair") {
            return "Pairing...";
        }
        if (action === "connect") {
            return "Connecting...";
        }
        if (action === "disconnect") {
            return "Disconnecting...";
        }
        if (action === "remove") {
            return "Removing...";
        }
        return "";
    }

    function _startDeviceAction(mac: string, action: string, cmd: var): void {
        busy = true;
        lastError = "";
        pendingMac = mac;
        pendingAction = action;
        _refreshAfterAction = true;
        _syncPendingLabels();
        actionProc.command = cmd;
        actionProc.running = true;
    }

    function _clearPendingAction(): void {
        pendingMac = "";
        pendingAction = "";
        _refreshAfterAction = false;
    }

    function _syncPendingLabels(): void {
        if (!root.devices || root.devices.length === 0) {
            return;
        }
        const label = root._actionLabel(root.pendingAction);
        root.devices = root.devices.map(item => {
            const isTarget = root.pendingMac !== "" && item.id === root.pendingMac;
            const base = item.baseDetail || item.detail || "Available";
            return {
                id: item.id,
                name: item.name,
                connected: item.connected,
                paired: item.paired,
                trusted: item.trusted,
                detail: isTarget && label !== "" ? label : base,
                baseDetail: base,
                secured: item.secured
            };
        });
    }

    function _isMacAddress(value: string): bool {
        if (!value) {
            return false;
        }
        return /^([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$/.test(value.trim());
    }

    function _resolveDeviceName(mac: string, rawName: string, infoAlias: string, infoName: string): string {
        const candidates = [infoName, infoAlias, rawName];
        for (let i = 0; i < candidates.length; i++) {
            const candidate = (candidates[i] || "").trim();
            if (candidate !== "" && !root._isMacAddress(candidate)) {
                return candidate;
            }
        }
        const suffix = mac ? mac.trim().slice(-5).toUpperCase() : "";
        return suffix ? `Bluetooth Device (${suffix})` : "Unknown Device";
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 8000
        running: true
        repeat: true
        onTriggered: {
            if (!root.busy && !root.scanning) {
                root.refresh();
            }
        }
    }

    Timer {
        id: busyGuard
        interval: 12000
        repeat: false
        onTriggered: {
            if (root.busy) {
                root.busy = false;
                root._clearPendingAction();
                root._syncPendingLabels();
                root.lastError = "Bluetooth operation timed out";
            }
        }
    }

    onBusyChanged: {
        if (busy) {
            busyGuard.restart();
        } else {
            busyGuard.stop();
        }
    }

    Process {
        id: statusProc
        command: ["bluetoothctl", "show"]
        stdout: SplitParser {
            onRead: function (line) {
                const match = line.match(/Powered:\s*(yes|no)/i);
                if (match) {
                    root.bluetoothEnabled = (match[1].toLowerCase() === "yes");
                }
            }
        }
        onExited: function () {
            if (root.bluetoothEnabled) {
                if (!root.busy && (!root.devices || root.devices.length === 0)) {
                    root.scanDevices();
                } else if (!root.busy) {
                    root.refreshDeviceListOnly();
                }
            } else {
                root.activeDevice = "";
                root.devices = [];
                root._clearPendingAction();
            }
        }
    }

    Process {
        id: discoverProc
        command: ["sh", "-c", "{ echo 'scan on'; sleep 3; echo 'scan off'; } | bluetoothctl >/dev/null 2>&1; true"]
        onExited: function () {
            root._btBuffer = [];
            listProc.running = true;
        }
    }

    Process {
        id: listProc
        command: ["sh", "-c", "bluetoothctl devices | while read -r _ mac rest; do " + "[ -z \"$mac\" ] && continue; " + "info=$(bluetoothctl info \"$mac\" 2>/dev/null); " + "conn=$(echo \"$info\" | grep -q 'Connected: yes' && echo 1 || echo 0); " + "paired=$(echo \"$info\" | grep -q 'Paired: yes' && echo 1 || echo 0); " + "trusted=$(echo \"$info\" | grep -q 'Trusted: yes' && echo 1 || echo 0); " + "alias=$(echo \"$info\" | sed -n 's/^[[:space:]]*Alias:[[:space:]]*//p' | head -n1); " + "iname=$(echo \"$info\" | sed -n 's/^[[:space:]]*Name:[[:space:]]*//p' | head -n1); " + "printf '%s|%s|%s|%s|%s|%s|%s\\n' \"$conn\" \"$paired\" \"$trusted\" \"$mac\" \"$rest\" \"$alias\" \"$iname\"; " + "done"]
        stdout: SplitParser {
            onRead: function (line) {
                const parts = line.trim().split("|");
                if (parts.length < 5) {
                    return;
                }
                const connected = parts[0] === "1";
                const paired = parts[1] === "1";
                const trusted = parts[2] === "1";
                const mac = (parts[3] || "").trim();
                if (!mac) {
                    return;
                }

                const rawName = (parts[4] || "").trim();
                const infoAlias = (parts[5] || "").trim();
                const infoName = (parts[6] || "").trim();
                const resolvedName = root._resolveDeviceName(mac, rawName, infoAlias, infoName);

                let baseDetail = "Available";
                if (connected) {
                    baseDetail = "Connected";
                } else if (paired) {
                    baseDetail = "Paired";
                }

                const isPending = root._refreshAfterAction && root.pendingMac !== "" && mac === root.pendingMac && root._actionLabel(root.pendingAction) !== "";
                const currentDetail = isPending ? root._actionLabel(root.pendingAction) : baseDetail;

                root._btBuffer.push({
                    id: mac,
                    name: resolvedName,
                    connected: connected,
                    paired: paired,
                    trusted: trusted,
                    detail: currentDetail,
                    baseDetail: baseDetail,
                    secured: false
                });
            }
        }
        onExited: function () {
            root.scanning = false;
            const sorted = root._btBuffer.slice().sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired));
            root.devices = sorted;
            const active = sorted.find(d => d.connected);
            root.activeDevice = active ? active.name : "";

            if (root._refreshAfterAction) {
                root._clearPendingAction();
                root.busy = false;
                root._syncPendingLabels();
            }
        }
    }

    Process {
        id: toggleProc
        onExited: function () {
            root.busy = false;
            root.refresh();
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
            if (exitCode !== 0 && root.lastError === "") {
                root.lastError = "Bluetooth action failed";
            }
            if (root._refreshAfterAction) {
                root.refreshDeviceListOnly();
            } else {
                root.busy = false;
                root._clearPendingAction();
                root.scanDevices();
            }
        }
    }
}
