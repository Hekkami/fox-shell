import QtQuick
import "../../Theme"

Rectangle {
    id: button

    property string text: ""
    property color fill: Qt.alpha(Theme.colors.muted_fg, 0.2)
    property color hoverFill: fill
    property color textColor: Theme.colors.bright_foreground
    property int textSize: 10
    property bool bold: false
    property bool active: true

    signal clicked

    height: 22
    radius: 6
    opacity: active ? 1.0 : 0.5
    color: area.containsMouse ? hoverFill : fill

    Text {
        anchors.centerIn: parent
        text: button.text
        color: button.textColor
        font.family: Theme.fontFamily
        font.pixelSize: button.textSize
        font.bold: button.bold
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: button.active
        cursorShape: Qt.PointingHandCursor
        onClicked: function (mouse) {
            mouse.accepted = true;
            button.clicked();
        }
    }
}
