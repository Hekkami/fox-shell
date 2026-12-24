import QtQuick
import QtQuick.Layouts
import "../../Theme"
import "../../components"

PopupPanel {
    id: popup

    required property string title
    required property bool isWifi
    property bool hasWifiHardware: true
    required property bool radioEnabled
    required property bool busy
    required property bool scanning
    property string activeItemId: ""
    required property string errorText
    required property var items

    property bool hasEthernet: false
    property bool ethConnected: false
    property string pendingSsid: ""

    signal toggleRadio
    signal toggleEthernet
    signal refreshList
    signal itemAction(string itemId, bool connected, string password)
    signal pairDevice(string mac)
    signal forgetItem(string itemId)

    readonly property bool showRadioControls: !popup.isWifi || popup.hasWifiHardware

    contentSpacing: 10

    onOpenChanged: {
        if (!open) {
            pendingSsid = "";
        } else {
            popup.refreshList();
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            Layout.fillWidth: true
            text: popup.title
            color: Theme.colors.bright_foreground
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.bold: true
        }

        Text {
            visible: popup.showRadioControls && popup.radioEnabled
            text: popup.scanning ? "…" : "↻"
            color: popup.scanning ? Theme.colors.accent : Theme.colors.muted_fg
            font.family: Theme.fontFamily
            font.pixelSize: 13

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: popup.refreshList()
            }
        }

        ToggleSwitch {
            visible: popup.showRadioControls
            checked: popup.radioEnabled
            active: !popup.busy
            onClicked: popup.toggleRadio()
        }
    }

    Rectangle {
        visible: popup.isWifi && popup.hasEthernet
        Layout.fillWidth: true
        height: 36
        radius: 8
        color: Qt.alpha(Theme.colors.lighter_background, 0.55)

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 8
                rightMargin: 8
            }
            spacing: 8

            Text {
                text: "󰈀"
                color: popup.ethConnected ? Theme.colors.accent : Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: 13
            }

            Text {
                Layout.fillWidth: true
                text: "Ethernet"
                color: Theme.colors.bright_foreground
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: popup.ethConnected
            }

            Text {
                text: popup.ethConnected ? "Connected" : "Disconnected"
                color: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !popup.busy
            cursorShape: Qt.PointingHandCursor
            onClicked: popup.toggleEthernet()
        }
    }

    Rectangle {
        visible: popup.showRadioControls
        Layout.fillWidth: true
        height: 1
        color: Qt.alpha(Theme.colors.muted_fg, 0.25)
    }

    WifiPasswordPrompt {
        id: passwordPrompt
        visible: popup.isWifi && popup.hasWifiHardware && popup.pendingSsid !== ""
        ssid: popup.pendingSsid
        onSubmitted: function (password) {
            const ssid = popup.pendingSsid;
            popup.pendingSsid = "";
            popup.itemAction(ssid, false, password);
        }
        onCancelled: popup.pendingSsid = ""
    }

    Text {
        visible: popup.errorText !== ""
        Layout.fillWidth: true
        text: popup.errorText
        color: Theme.colors.red
        font.family: Theme.fontFamily
        font.pixelSize: 11
        wrapMode: Text.Wrap
    }

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 8
        Layout.bottomMargin: 8
        horizontalAlignment: Text.AlignHCenter
        visible: popup.showRadioControls && (!popup.radioEnabled || !popup.items || popup.items.length === 0)
        text: !popup.radioEnabled ? popup.title + " disabled" : (popup.scanning ? "Scanning..." : "No items found")
        color: Theme.colors.muted_fg
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }

    Flickable {
        id: listFlick
        ScrollHint {
            target: listFlick
        }
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(220, listColumn.implicitHeight)
        visible: popup.showRadioControls && popup.radioEnabled && popup.items && popup.items.length > 0
        contentHeight: listColumn.implicitHeight
        clip: true

        ColumnLayout {
            id: listColumn
            width: parent.width
            spacing: 4

            Repeater {
                model: popup.items

                delegate: DeviceRow {
                    required property var modelData
                    item: modelData
                    busy: popup.busy
                    working: popup.busy && popup.activeItemId === modelData.id
                    isWifi: popup.isWifi
                    onActivated: {
                        if (popup.isWifi && !modelData.connected && modelData.secured) {
                            popup.pendingSsid = modelData.id;
                            passwordPrompt.focusInput();
                        } else {
                            popup.itemAction(modelData.id, modelData.connected, "");
                        }
                    }
                    onPairRequested: popup.pairDevice(modelData.id)
                    onForgetRequested: popup.forgetItem(modelData.id)
                }
            }
        }
    }
}
