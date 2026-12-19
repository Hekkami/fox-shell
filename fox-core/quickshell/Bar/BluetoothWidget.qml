import QtQuick
import QtQuick.Layouts
import "./components"
import "./services"
import "../Theme"

Rectangle {
    id: btWidget

    property bool menuOpen: false

    signal toggleRequested
    signal popupDismissed

    onMenuOpenChanged: {
        if (menuOpen) {
            btService.refresh();
        }
    }

    BluetoothService {
        id: btService
    }

    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14
    radius: 12
    color: btMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.55)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: btService.bluetoothEnabled ? "\uf293" : "\uf294"
            color: {
                if (!btService.bluetoothEnabled)
                    return Theme.colors.red;
                if (btService.activeDevice !== "")
                    return Theme.colors.bright_green;
                return Theme.colors.bright_foreground;
            }
            font.pixelSize: Theme.fontSize
            font.family: Theme.iconFontFamily
        }
    }

    MouseArea {
        id: btMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btWidget.toggleRequested()
    }

    DeviceListPopup {
        id: btPopup
        open: btWidget.menuOpen
        onDismissRequested: btWidget.popupDismissed()
        title: "Bluetooth"
        isWifi: false
        hasWifiHardware: false
        radioEnabled: btService.bluetoothEnabled
        busy: btService.busy
        scanning: btService.scanning
        activeItemId: btService.pendingMac
        errorText: btService.lastError
        items: btService.devices

        onToggleRadio: btService.toggleRadio()
        onRefreshList: btService.scanDevices()
        onItemAction: function (itemId, connected, password) {
            btService.toggleDeviceConnection(itemId, connected);
        }
        onPairDevice: function (mac) {
            btService.pairDevice(mac);
        }
        onForgetItem: function (itemId) {
            btService.removeDevice(itemId);
        }
    }
}
