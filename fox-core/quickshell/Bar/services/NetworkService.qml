pragma Singleton

import Quickshell
import QtQuick
import Quickshell.Networking

Singleton {
    id: root

    function deviceOfType(type: var): var {
        return Networking.devices.values.find(device => device.type === type) ?? null;
    }

    readonly property var wifiDevice: deviceOfType(DeviceType.Wifi)
    readonly property var wiredDevice: deviceOfType(DeviceType.Wired)

    function rawNetworks(): var {
        return wifiDevice ? wifiDevice.networks.values : [];
    }

    function needsPassword(type: var): bool {
        return type !== WifiSecurityType.Open && type !== WifiSecurityType.Owe;
    }

    function securityLabel(type: var): string {
        switch (type) {
        case WifiSecurityType.StaticWep:
        case WifiSecurityType.DynamicWep:
            return "WEP";
        case WifiSecurityType.WpaPsk:
        case WifiSecurityType.WpaEap:
            return "WPA";
        case WifiSecurityType.Wpa2Psk:
        case WifiSecurityType.Wpa2Eap:
            return "WPA2";
        case WifiSecurityType.Sae:
        case WifiSecurityType.Wpa3SuiteB192:
            return "WPA3";
        default:
            return "";
        }
    }

    function networkDetail(network: var): string {
        if (network.state === ConnectionState.Connecting) {
            return "Connecting...";
        }
        if (network.state === ConnectionState.Disconnecting) {
            return "Disconnecting...";
        }
        const signal = Math.round(network.signalStrength * 100) + "%";
        const security = securityLabel(network.security);
        return security !== "" ? signal + " · " + security : signal;
    }

    function networkItems(): var {
        const items = rawNetworks().filter(n => n.name !== "").map(network => ({
                    "id": network.name,
                    "name": network.name,
                    "connected": network.connected,
                    "paired": network.known,
                    "detail": networkDetail(network),
                    "secured": needsPassword(network.security)
                }));
        return items.sort((a, b) => b.connected - a.connected);
    }

    readonly property bool hasWifi: wifiDevice !== null
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool ethConnected: wiredDevice !== null && wiredDevice.connected
    readonly property string ethDevice: wiredDevice ? wiredDevice.name : ""

    readonly property var wifiNetworks: networkItems()
    readonly property string activeSsid: {
        const connected = wifiNetworks.find(network => network.connected);
        return connected ? connected.name : "";
    }

    readonly property string activeKind: ethConnected ? "ethernet" : (activeSsid !== "" ? "wifi" : "none")
    readonly property bool scanning: wifiDevice !== null && wifiDevice.scannerEnabled
    readonly property string pendingSsid: {
        const working = rawNetworks().find(network => network.stateChanging);
        return working ? working.name : "";
    }
    readonly property bool busy: pendingSsid !== ""
    readonly property string lastError: ""

    function findNetwork(ssid: string): var {
        return rawNetworks().find(network => network.name === ssid) ?? null;
    }

    function toggleWifiRadio(): void {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function toggleEthernet(): void {
        if (!wiredDevice) {
            return;
        }
        if (wiredDevice.connected) {
            wiredDevice.disconnect();
        } else if (wiredDevice.network) {
            wiredDevice.network.connect();
        }
    }

    function scanWifi(): void {
        if (!wifiDevice || !wifiEnabled) {
            return;
        }
        wifiDevice.scannerEnabled = true;
        scanTimer.restart();
    }

    function toggleWifiConnection(ssid: string, currentlyConnected: bool, password: string): void {
        const network = findNetwork(ssid);
        if (!network) {
            return;
        }

        if (currentlyConnected) {
            network.disconnect();
        } else if (password && password.length > 0) {
            network.connectWithPsk(password);
        } else {
            network.connect();
        }
    }

    function forgetWifiProfile(ssid: string): void {
        const network = findNetwork(ssid);
        if (network) {
            network.forget();
        }
    }

    Timer {
        id: scanTimer
        interval: 15000
        repeat: false
        onTriggered: {
            if (root.wifiDevice) {
                root.wifiDevice.scannerEnabled = false;
            }
        }
    }
}
