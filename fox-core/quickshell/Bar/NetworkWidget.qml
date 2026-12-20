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

    onMenuOpenChanged: {
        if (menuOpen) {
            netService.refresh();
        }
    }

    NetworkService {
        id: netService
    }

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
                if (netService.activeKind === "ethernet")
                    return "\uf0ac";
                if (netService.hasWifi && (netService.activeKind === "wifi" || netService.wifiEnabled))
                    return "\uf1eb";
                return "\uf00d";
            }
            color: {
                if (netService.activeKind === "ethernet")
                    return Theme.colors.bright_green;
                if (netService.activeKind === "wifi")
                    return Theme.colors.accent;
                if (netService.hasWifi && netService.wifiEnabled)
                    return Theme.colors.bright_foreground;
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
        id: netPopup
        open: netWidget.menuOpen
        onDismissRequested: netWidget.popupDismissed()
        title: "Network"
        isWifi: true
        hasWifiHardware: netService.hasWifi
        radioEnabled: netService.wifiEnabled
        busy: netService.busy
        scanning: netService.scanning
        errorText: netService.lastError
        items: netService.wifiNetworks
        hasEthernet: netService.ethDevice !== ""
        ethConnected: netService.ethConnected

        onToggleRadio: netService.toggleWifiRadio()
        onToggleEthernet: netService.toggleEthernet()
        onRefreshList: netService.scanWifi()
        onItemAction: function (itemId, connected, password) {
            netService.toggleWifiConnection(itemId, connected, password);
        }
        onForgetItem: function (itemId) {
            netService.forgetWifiProfile(itemId);
        }
    }
}
