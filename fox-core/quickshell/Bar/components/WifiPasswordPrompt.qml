import QtQuick
import QtQuick.Layouts
import "../../Theme"

Rectangle {
    id: prompt

    property string ssid: ""

    signal submitted(string password)
    signal cancelled

    function focusInput(): void {
        field.text = "";
        field.forceActiveFocus();
    }

    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + 16
    radius: 10
    color: Qt.alpha(Theme.colors.lighter_background, 0.7)

    ColumnLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 8
        }
        spacing: 6

        Text {
            Layout.fillWidth: true
            text: "Password for " + prompt.ssid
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
                id: field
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
                onAccepted: prompt.submitted(text)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            LabelButton {
                Layout.fillWidth: true
                height: 26
                text: "Cancel"
                textSize: 11
                onClicked: prompt.cancelled()
            }

            LabelButton {
                Layout.fillWidth: true
                height: 26
                text: "Connect"
                fill: Theme.colors.accent
                textColor: Theme.colors.background
                textSize: 11
                bold: true
                onClicked: prompt.submitted(field.text)
            }
        }
    }
}
