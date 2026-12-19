// Reusable popup anchored below the top bar for listing and managing
// Wi-Fi networks or Bluetooth devices with click-outside dismissal.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../Theme"

PanelWindow {
    id: popup

    property bool open: false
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
    property string passwordInput: ""

    readonly property bool showRadioControls: !popup.isWifi || popup.hasWifiHardware

    signal dismissRequested
    signal toggleRadio
    signal toggleEthernet
    signal refreshList
    signal itemAction(string itemId, bool connected, string password)
    signal pairDevice(string mac)
    signal forgetItem(string itemId)

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: 44
        bottom: 0
        left: 0
        right: 0
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    visible: open

    onVisibleChanged: {
        if (!visible) {
            pendingSsid = "";
            passwordInput = "";
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: popup.dismissRequested()
    }

    Rectangle {
        id: card
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.top
        }
        width: 340
        implicitHeight: contentCol.implicitHeight + 24
        radius: 16
        color: Qt.alpha(Theme.colors.background, 0.94)
        border.width: 1
        border.color: Theme.colors.lighter_background

        MouseArea {
            anchors.fill: parent
            onClicked: function (mouse) {
                mouse.accepted = true;
            }
        }

        ColumnLayout {
            id: contentCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 12
            }
            spacing: 10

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

                Rectangle {
                    visible: popup.showRadioControls
                    width: 38
                    height: 22
                    radius: 11
                    color: popup.radioEnabled ? Theme.colors.accent : Qt.alpha(Theme.colors.muted_fg, 0.3)

                    Rectangle {
                        width: 16
                        height: 16
                        radius: 8
                        y: 3
                        x: popup.radioEnabled ? 19 : 3
                        color: popup.radioEnabled ? Theme.colors.background : Theme.colors.bright_foreground

                        Behavior on x {
                            NumberAnimation {
                                duration: 120
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !popup.busy
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.toggleRadio()
                    }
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

            Rectangle {
                visible: popup.isWifi && popup.hasWifiHardware && popup.pendingSsid !== ""
                Layout.fillWidth: true
                implicitHeight: pwdCol.implicitHeight + 16
                radius: 10
                color: Qt.alpha(Theme.colors.lighter_background, 0.7)

                ColumnLayout {
                    id: pwdCol
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 8
                    }
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        text: "Password for " + popup.pendingSsid
                        color: Theme.colors.bright_foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 30
                        radius: 6
                        color: Theme.colors.background

                        TextInput {
                            id: pwdField
                            anchors {
                                fill: parent
                                leftMargin: 8
                                rightMargin: 8
                            }
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            color: Theme.colors.bright_foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            text: popup.passwordInput
                            onTextChanged: popup.passwordInput = text
                            onAccepted: connectBtnMouse.clicked(null)
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            height: 26
                            radius: 6
                            color: Qt.alpha(Theme.colors.muted_fg, 0.2)

                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                color: Theme.colors.bright_foreground
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    popup.pendingSsid = "";
                                    popup.passwordInput = "";
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 26
                            radius: 6
                            color: Theme.colors.accent

                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: Theme.colors.background
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true
                            }

                            MouseArea {
                                id: connectBtnMouse
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    const ssid = popup.pendingSsid;
                                    const pwd = popup.passwordInput;
                                    popup.pendingSsid = "";
                                    popup.passwordInput = "";
                                    popup.itemAction(ssid, false, pwd);
                                }
                            }
                        }
                    }
                }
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
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(220, listCol.implicitHeight)
                visible: popup.showRadioControls && popup.radioEnabled && popup.items && popup.items.length > 0
                contentHeight: listCol.implicitHeight
                clip: true

                ColumnLayout {
                    id: listCol
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: popup.items

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isItemBusy: popup.busy && popup.activeItemId === modelData.id
                            Layout.fillWidth: true
                            height: 40
                            radius: 8
                            color: isItemBusy ? Qt.alpha(Theme.colors.accent, 0.16) : (rowMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.7) : "transparent")

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                z: 0
                                hoverEnabled: true
                                enabled: !popup.busy
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (popup.isWifi && !modelData.connected && modelData.secured) {
                                        popup.pendingSsid = modelData.id;
                                        popup.passwordInput = "";
                                        pwdField.forceActiveFocus();
                                    } else {
                                        popup.itemAction(modelData.id, modelData.connected, "");
                                    }
                                }
                            }

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 8
                                    rightMargin: 8
                                }
                                z: 1
                                spacing: 8

                                Rectangle {
                                    width: 24
                                    height: 24
                                    radius: 12
                                    color: isItemBusy ? Qt.alpha(Theme.colors.accent, 0.3) : (modelData.connected ? Theme.colors.accent : Qt.alpha(Theme.colors.muted_fg, 0.2))

                                    Text {
                                        anchors.centerIn: parent
                                        text: isItemBusy ? "…" : (modelData.connected ? "✓" : "•")
                                        color: isItemBusy ? Theme.colors.accent : (modelData.connected ? Theme.colors.background : Theme.colors.muted_fg)
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: true
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: Theme.colors.bright_foreground
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: modelData.connected || isItemBusy
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.detail
                                        color: isItemBusy ? Theme.colors.accent : Theme.colors.muted_fg
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    visible: !popup.isWifi && !modelData.paired
                                    height: 22
                                    width: 58
                                    radius: 6
                                    z: 2
                                    opacity: popup.busy ? 0.5 : 1.0
                                    color: pairMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.85) : Theme.colors.accent

                                    Text {
                                        anchors.centerIn: parent
                                        text: isItemBusy ? "…" : "Pair"
                                        color: Theme.colors.background
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: pairMouse
                                        anchors.fill: parent
                                        z: 3
                                        hoverEnabled: true
                                        enabled: !popup.busy
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: function (mouse) {
                                            mouse.accepted = true;
                                            popup.pairDevice(modelData.id);
                                        }
                                    }
                                }

                                Rectangle {
                                    visible: popup.isWifi || modelData.paired
                                    height: 22
                                    width: 46
                                    radius: 6
                                    z: 2
                                    opacity: popup.busy ? 0.5 : 1.0
                                    color: forgetMouse.containsMouse ? Qt.alpha(Theme.colors.red, 0.35) : Qt.alpha(Theme.colors.muted_fg, 0.2)

                                    Text {
                                        anchors.centerIn: parent
                                        text: isItemBusy ? "…" : "Forget"
                                        color: Theme.colors.bright_foreground
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                    }

                                    MouseArea {
                                        id: forgetMouse
                                        anchors.fill: parent
                                        z: 3
                                        hoverEnabled: true
                                        enabled: !popup.busy
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: function (mouse) {
                                            mouse.accepted = true;
                                            popup.forgetItem(modelData.id);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
