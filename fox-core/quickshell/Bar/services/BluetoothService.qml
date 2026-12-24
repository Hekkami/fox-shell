pragma Singleton

import Quickshell
import QtQuick
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool bluetoothEnabled: adapter !== null && adapter.enabled
    readonly property bool scanning: adapter !== null && adapter.discovering
    readonly property var devices: btItems()
    readonly property string activeDevice: {
        const connected = devices.find(device => device.connected);
        return connected ? connected.name : "";
    }
    readonly property string pendingMac: {
        const working = rawDevices().find(device => isWorking(device));
        return working ? working.address : "";
    }
    readonly property bool busy: pendingMac !== ""
    readonly property string lastError: ""

    property var pairingDevice: null

    function rawDevices(): var {
        return adapter ? adapter.devices.values : [];
    }

    function isWorking(device: var): bool {
        return device.pairing || device.state === BluetoothDeviceState.Connecting || device.state === BluetoothDeviceState.Disconnecting;
    }

    function deviceDetail(device: var): string {
        if (device.pairing) {
            return "Pairing...";
        }
        if (device.state === BluetoothDeviceState.Connecting) {
            return "Connecting...";
        }
        if (device.state === BluetoothDeviceState.Disconnecting) {
            return "Disconnecting...";
        }
        if (device.connected) {
            return "Connected";
        }
        if (device.paired) {
            return "Paired";
        }
        return "Available";
    }

    function btItems(): var {
        const items = rawDevices().map(device => ({
                    "id": device.address,
                    "name": device.name || device.address,
                    "connected": device.connected,
                    "paired": device.paired,
                    "detail": deviceDetail(device),
                    "secured": false
                }));
        return items.sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired));
    }

    function findDevice(mac: string): var {
        return rawDevices().find(device => device.address === mac) ?? null;
    }

    function toggleRadio(): void {
        if (adapter) {
            adapter.enabled = !adapter.enabled;
        }
    }

    function scanDevices(): void {
        if (!adapter || !adapter.enabled) {
            return;
        }
        adapter.discovering = true;
        scanTimer.restart();
    }

    function toggleDeviceConnection(mac: string, currentlyConnected: bool): void {
        const device = findDevice(mac);
        if (!device) {
            return;
        }
        if (currentlyConnected) {
            device.disconnect();
        } else {
            device.connect();
        }
    }

    function pairDevice(mac: string): void {
        const device = findDevice(mac);
        if (!device) {
            return;
        }
        pairingDevice = device;
        device.pair();
    }

    function removeDevice(mac: string): void {
        const device = findDevice(mac);
        if (device) {
            device.forget();
        }
    }

    Connections {
        target: root.pairingDevice

        function onPairedChanged(): void {
            if (!root.pairingDevice || !root.pairingDevice.paired) {
                return;
            }
            root.pairingDevice.trusted = true;
            root.pairingDevice.connect();
            root.pairingDevice = null;
        }
    }

    Timer {
        id: scanTimer
        interval: 8000
        repeat: false
        onTriggered: {
            if (root.adapter) {
                root.adapter.discovering = false;
            }
        }
    }
}
