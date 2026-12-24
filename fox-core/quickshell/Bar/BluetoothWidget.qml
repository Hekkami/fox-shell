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

    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14
    radius: 12
    color: btMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.55)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: BluetoothService.bluetoothEnabled ? "\uf293" : "\uf294"
            color: {
                if (!BluetoothService.bluetoothEnabled) {
                    return Theme.colors.red;
                }
                if (BluetoothService.activeDevice !== "") {
                    return Theme.colors.bright_blue;
                }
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
        open: btWidget.menuOpen
        onDismissRequested: btWidget.popupDismissed()
        title: "Bluetooth"
        isWifi: false
        hasWifiHardware: false
        radioEnabled: BluetoothService.bluetoothEnabled
        busy: BluetoothService.busy
        scanning: BluetoothService.scanning
        activeItemId: BluetoothService.pendingMac
        errorText: BluetoothService.lastError
        items: BluetoothService.devices

        onToggleRadio: BluetoothService.toggleRadio()
        onRefreshList: BluetoothService.scanDevices()
        onItemAction: function (itemId, connected, password) {
            BluetoothService.toggleDeviceConnection(itemId, connected);
        }
        onPairDevice: function (mac) {
            BluetoothService.pairDevice(mac);
        }
        onForgetItem: function (itemId) {
            BluetoothService.removeDevice(itemId);
        }
    }
}
