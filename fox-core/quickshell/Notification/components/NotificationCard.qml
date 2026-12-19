import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import "../../Theme"

Rectangle {
    id: card

    required property var notificationData

    readonly property bool isCritical: Boolean(notificationData && notificationData.urgency === NotificationUrgency.Critical)

    implicitWidth: parent ? parent.width : 340
    implicitHeight: cardLayout.implicitHeight + 24
    radius: 12
    color: Qt.alpha(Theme.colors.background, 0.95)
    border.width: 1
    border.color: isCritical ? Theme.colors.red : Theme.colors.lighter_background

    Timer {
        interval: {
            const timeout = (card.notificationData && card.notificationData.expireTimeout !== undefined) ? card.notificationData.expireTimeout : 0;
            return (timeout > 0 ? timeout : 5) * 1000;
        }
        running: true
        repeat: false
        onTriggered: {
            if (card.notificationData) {
                card.notificationData.expire();
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (card.notificationData) {
                card.notificationData.dismiss();
            }
        }
    }

    ColumnLayout {
        id: cardLayout
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            margins: 12
        }
        spacing: 4

        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: (card.notificationData && card.notificationData.appName) ? card.notificationData.appName : "Notification"
                color: Theme.colors.accent
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                text: "✕"
                color: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
        }

        Text {
            Layout.fillWidth: true
            text: (card.notificationData && card.notificationData.summary) ? card.notificationData.summary : ""
            color: Theme.colors.bright_foreground
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.bold: true
            wrapMode: Text.Wrap
            visible: text !== ""
        }

        Text {
            Layout.fillWidth: true
            text: (card.notificationData && card.notificationData.body) ? card.notificationData.body : ""
            color: Theme.colors.foreground
            font.family: Theme.fontFamily
            font.pixelSize: 13
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            visible: text !== ""
        }
    }
}
