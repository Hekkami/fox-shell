import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../Theme"

Rectangle {
    id: card

    property bool authenticating: false
    property string errorMessage: ""
    property bool activeScreen: true

    signal passwordSubmitted(string password)

    implicitWidth: 380
    implicitHeight: cardLayout.implicitHeight + 48
    radius: 16
    color: Qt.alpha(Theme.colors.background, 0.92)
    border.width: 1
    border.color: errorMessage !== "" ? Theme.colors.red : Theme.colors.lighter_background

    transform: Translate {
        id: shakeOffset
        x: 0
    }

    function focusInput() {
        if (activeScreen)
            passwordField.forceActiveFocus();
    }

    function clearInput() {
        passwordField.text = "";
    }

    Connections {
        target: card
        function onErrorMessageChanged() {
            if (card.errorMessage !== "") {
                passwordField.text = "";
                shakeAnim.restart();
            }
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation {
            target: shakeOffset
            property: "x"
            to: -10
            duration: 45
        }
        NumberAnimation {
            target: shakeOffset
            property: "x"
            to: 10
            duration: 45
        }
        NumberAnimation {
            target: shakeOffset
            property: "x"
            to: -6
            duration: 45
        }
        NumberAnimation {
            target: shakeOffset
            property: "x"
            to: 6
            duration: 45
        }
        NumberAnimation {
            target: shakeOffset
            property: "x"
            to: 0
            duration: 45
        }
    }

    ColumnLayout {
        id: cardLayout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 24
        spacing: 14

        // Large clock
        Text {
            id: clockText
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            color: Theme.colors.bright_foreground
            font.family: Theme.fontFamily
            font.pixelSize: 52
            font.weight: Font.Bold

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }

        // Date
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.locale("en_US").toString(new Date(), "dddd, MMM d")
            color: Theme.colors.muted_fg
            font.family: Theme.fontFamily
            font.pixelSize: 14
        }

        // User
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Text {
                text: ""
                color: Theme.colors.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 14
            }

            Text {
                text: Quickshell.env("USER") || "user"
                color: Theme.colors.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 15
            }
        }

        // Password field
        TextField {
            id: passwordField
            Layout.fillWidth: true
            implicitHeight: 42
            leftPadding: 14
            rightPadding: 14
            echoMode: TextInput.Password
            placeholderText: card.authenticating ? "Verifying..." : "Password..."
            enabled: !card.authenticating
            color: Theme.colors.foreground
            placeholderTextColor: Theme.colors.muted_fg
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            focus: card.activeScreen

            background: Rectangle {
                radius: 10
                color: Theme.colors.dark_background
                border.width: passwordField.activeFocus ? 2 : 1
                border.color: card.errorMessage !== "" ? Theme.colors.red : (passwordField.activeFocus ? Theme.colors.accent : Theme.colors.lighter_background)
            }

            Keys.onReturnPressed: card.passwordSubmitted(passwordField.text)
            Keys.onEnterPressed: card.passwordSubmitted(passwordField.text)
        }

        // Error message
        Text {
            Layout.alignment: Qt.AlignHCenter
            visible: card.errorMessage !== ""
            text: card.errorMessage
            color: Theme.colors.red
            font.family: Theme.fontFamily
            font.pixelSize: 13
        }
    }
}
