import QtQuick
import QtQuick.Layouts
import "./components"
import "./services"
import "../Theme"

Rectangle {
    id: netWidget

    property bool menuOpen: false

    signal toggleRequested
    signal popupDismissed

    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14
    radius: 12
    color: netMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.55)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: {
                if (NetworkService.activeKind === "ethernet") {
                    return "\uf0ac";
                }
                if (NetworkService.hasWifi && (NetworkService.activeKind === "wifi" || NetworkService.wifiEnabled)) {
                    return "\uf1eb";
                }
                return "\uf00d";
            }
            color: {
                if (["ethernet", "wifi"].includes(NetworkService.activeKind))
                    return Theme.colors.bright_green;
                if (NetworkService.hasWifi && NetworkService.wifiEnabled) {
                    return Theme.colors.bright_foreground;
                }
                return Theme.colors.red;
            }
            font.pixelSize: Theme.fontSize
            font.family: Theme.iconFontFamily
        }
    }

    MouseArea {
        id: netMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: netWidget.toggleRequested()
    }

    DeviceListPopup {
        open: netWidget.menuOpen
        title: "Network"
        isWifi: true
        hasWifiHardware: NetworkService.hasWifi
        radioEnabled: NetworkService.wifiEnabled
        busy: NetworkService.busy
        scanning: NetworkService.scanning
        activeItemId: NetworkService.pendingSsid
        errorText: NetworkService.lastError
        items: NetworkService.wifiNetworks

        hasEthernet: NetworkService.ethDevice !== ""
        ethConnected: NetworkService.ethConnected

        onDismissRequested: netWidget.popupDismissed()
        onToggleRadio: NetworkService.toggleWifiRadio()
        onToggleEthernet: NetworkService.toggleEthernet()
        onRefreshList: NetworkService.scanWifi()
        onItemAction: function (itemId, connected, password) {
            NetworkService.toggleWifiConnection(itemId, connected, password);
        }
        onForgetItem: function (itemId) {
            NetworkService.forgetWifiProfile(itemId);
        }
    }
}
