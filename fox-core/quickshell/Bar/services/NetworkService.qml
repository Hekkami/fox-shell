import QtQuick
import Quickshell.Io

Item {
    id: root

    // "ethernet" | "wifi" | "none"
    property string activeKind: "none"
    property bool hasWifi: false
    property bool wifiEnabled: false
    property bool ethConnected: false
    property string ethDevice: ""
    property string activeSsid: ""
    property bool busy: false
    property bool scanning: false
    property string lastError: ""

    // Active per-SSID action feedback for UI loading states
    property string pendingSsid: ""
    // "" | "connect" | "disconnect" | "forget"
    property string pendingAction: ""
    property bool _refreshAfterAction: false

    // Items: { id, name, connected, paired, detail, baseDetail, secured }
    property var wifiNetworks: []
    property var _wifiBuffer: []

    readonly property bool isConnected: activeKind !== "none"

    function refresh(): void {
        if (!stateProc.running) {
            stateProc.running = true;
        }
    }

    function scanWifi(): void {
        if (!hasWifi || !wifiEnabled) {
            wifiNetworks = [];
            return;
        }
        if (rescanProc.running || listProc.running) {
            return;
        }
        lastError = "";
        scanning = true;
        _wifiBuffer = [];
        rescanProc.running = true;
    }

    function refreshWifiListOnly(): void {
        if (!hasWifi || !wifiEnabled) {
            wifiNetworks = [];
            _clearPendingAction();
            busy = false;
            return;
        }
        if (listProc.running) {
            return;
        }
        _wifiBuffer = [];
        listProc.running = true;
    }

    function toggleWifiRadio(): void {
        if (busy || !hasWifi)
            return;
        busy = true;
        lastError = "";
        _clearPendingAction();
        actionProc.command = ["nmcli", "radio", "wifi", wifiEnabled ? "off" : "on"];
        actionProc.running = true;
    }

    function toggleEthernet(): void {
        if (busy || ethDevice === "")
            return;
        busy = true;
        lastError = "";
        _clearPendingAction();
        actionProc.command = ethConnected ? ["nmcli", "device", "disconnect", ethDevice] : ["nmcli", "device", "connect", ethDevice];
        actionProc.running = true;
    }

    function toggleWifiConnection(ssid: string, currentlyConnected: bool, password: string): void {
        if (busy || !ssid || !hasWifi)
            return;
        const action = currentlyConnected ? "disconnect" : "connect";
        let cmd;
        if (currentlyConnected) {
            cmd = ["nmcli", "connection", "down", ssid];
        } else if (password && password.length > 0) {
            cmd = ["nmcli", "device", "wifi", "connect", ssid, "password", password];
        } else {
            cmd = ["nmcli", "device", "wifi", "connect", ssid];
        }
        _startNetworkAction(ssid, action, cmd);
    }

    function forgetWifiProfile(ssid: string): void {
        if (busy || !ssid || !hasWifi)
            return;
        _startNetworkAction(ssid, "forget", ["nmcli", "connection", "delete", ssid]);
    }

    function _actionLabel(action: string): string {
        if (action === "connect")
            return "Connecting...";
        if (action === "disconnect")
            return "Disconnecting...";
        if (action === "forget")
            return "Forgetting...";
        return "";
    }

    function _startNetworkAction(ssid: string, action: string, cmd: var): void {
        busy = true;
        lastError = "";
        pendingSsid = ssid;
        pendingAction = action;
        _refreshAfterAction = true;
        _syncPendingLabels();
        actionProc.command = cmd;
        actionProc.running = true;
    }

    function _clearPendingAction(): void {
        pendingSsid = "";
        pendingAction = "";
        _refreshAfterAction = false;
    }

    function _syncPendingLabels(): void {
        if (!root.wifiNetworks || root.wifiNetworks.length === 0)
            return;
        const label = root._actionLabel(root.pendingAction);
        root.wifiNetworks = root.wifiNetworks.map(item => {
            const isTarget = root.pendingSsid !== "" && item.id === root.pendingSsid;
            const base = item.baseDetail || item.detail || "";
            return {
                id: item.id,
                name: item.name,
                connected: item.connected,
                paired: item.paired,
                detail: isTarget && label !== "" ? label : base,
                baseDetail: base,
                secured: item.secured
            };
        });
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
                root.lastError = "Network operation timed out";
            }
        }
    }

    onBusyChanged: {
        if (busy)
            busyGuard.restart();
        else
            busyGuard.stop();
    }

    Process {
        id: stateProc
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE,DEVICE device; echo '---RADIO---'; nmcli radio wifi"]
        property bool readingRadio: false
        property string foundEthDev: ""
        property bool foundEthConn: false
        property bool foundHasWifi: false
        property bool foundWifiConn: false
        property bool foundRadioEnabled: false

        onRunningChanged: {
            if (running) {
                readingRadio = false;
                foundEthDev = "";
                foundEthConn = false;
                foundHasWifi = false;
                foundWifiConn = false;
                foundRadioEnabled = false;
            }
        }

        stdout: SplitParser {
            onRead: function (line) {
                const trimmed = line.trim();
                if (trimmed === "---RADIO---") {
                    stateProc.readingRadio = true;
                    return;
                }
                if (!stateProc.readingRadio) {
                    const parts = trimmed.split(":");
                    if (parts.length < 3)
                        return;
                    const type = parts[0];
                    const state = parts[1];
                    const dev = parts[2];
                    if (type === "ethernet") {
                        stateProc.foundEthDev = dev;
                        if (state === "connected")
                            stateProc.foundEthConn = true;
                    } else if (type === "wifi") {
                        stateProc.foundHasWifi = true;
                        if (state === "connected")
                            stateProc.foundWifiConn = true;
                    }
                } else {
                    const low = trimmed.toLowerCase();
                    if (low === "enabled" || low === "disabled") {
                        stateProc.foundRadioEnabled = (low === "enabled");
                    }
                }
            }
        }

        onExited: function () {
            root.ethDevice = foundEthDev;
            root.ethConnected = foundEthConn;
            root.hasWifi = foundHasWifi;
            root.wifiEnabled = foundHasWifi ? foundRadioEnabled : false;

            if (foundEthConn) {
                root.activeKind = "ethernet";
            } else if (foundHasWifi && foundWifiConn) {
                root.activeKind = "wifi";
            } else {
                root.activeKind = "none";
            }

            if (root.hasWifi && root.wifiEnabled) {
                if (!root.busy && (!root.wifiNetworks || root.wifiNetworks.length === 0)) {
                    root.scanWifi();
                } else if (!root.busy) {
                    root.refreshWifiListOnly();
                }
            } else {
                root.activeSsid = "";
                root.wifiNetworks = [];
                root._clearPendingAction();
            }
        }
    }

    Process {
        id: rescanProc
        command: ["nmcli", "device", "wifi", "rescan"]
        onExited: function () {
            root._wifiBuffer = [];
            listProc.running = true;
        }
    }

    Process {
        id: listProc
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi", "list"]
        stdout: SplitParser {
            onRead: function (line) {
                const parts = line.split(":");
                if (parts.length < 4)
                    return;
                const inUse = parts[0].trim() === "*";
                const ssid = parts[1].trim();
                const signal = parts[2].trim();
                const sec = parts[3].trim();
                if (!ssid)
                    return;

                const exists = root._wifiBuffer.some(n => n.id === ssid);
                if (!exists) {
                    const baseDetail = signal + "%" + (sec ? " · " + sec : "");
                    const isPending = root._refreshAfterAction && root.pendingSsid !== "" && ssid === root.pendingSsid && root._actionLabel(root.pendingAction) !== "";
                    const currentDetail = isPending ? root._actionLabel(root.pendingAction) : baseDetail;

                    root._wifiBuffer.push({
                        id: ssid,
                        name: ssid,
                        connected: inUse,
                        paired: false,
                        detail: currentDetail,
                        baseDetail: baseDetail,
                        secured: sec !== "" && sec !== "--"
                    });
                }
            }
        }
        onExited: function () {
            root.scanning = false;
            const sorted = root._wifiBuffer.slice().sort((a, b) => (b.connected - a.connected));
            root.wifiNetworks = sorted;
            const active = sorted.find(n => n.connected);
            root.activeSsid = active ? active.name : "";

            if (root._refreshAfterAction) {
                root._clearPendingAction();
                root.busy = false;
                root._syncPendingLabels();
            }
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
                root.lastError = "Network action failed";
            }
            if (root._refreshAfterAction) {
                root.refreshWifiListOnly();
            } else {
                root.busy = false;
                root._clearPendingAction();
                root.refresh();
            }
        }
    }
}
