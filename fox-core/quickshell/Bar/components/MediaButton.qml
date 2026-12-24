import QtQuick
import QtQuick.Layouts
import "../../Theme"

Rectangle {
    id: button

    property string icon: ""
    property color iconColor: Theme.colors.bright_foreground
    property bool highlighted: false
    property bool active: true

    signal clicked

    Layout.fillWidth: true
    height: 28
    radius: 8
    color: {
        if (highlighted) {
            return mouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.35) : Qt.alpha(Theme.colors.lighter_background, 0.7);
        }
        return mouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.85) : Qt.alpha(Theme.colors.lighter_background, 0.55);
    }

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.iconColor
        font.pixelSize: Theme.fontSize
        font.family: Theme.iconFontFamily
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: button.active
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
