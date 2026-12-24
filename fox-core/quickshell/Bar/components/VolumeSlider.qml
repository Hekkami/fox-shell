import QtQuick
import "../../Theme"

Item {
    id: slider

    property int value: 0
    property bool muted: false

    signal moved(int percent)

    implicitHeight: 22
    readonly property real ratio: Math.max(0, Math.min(1, value / 100))

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Qt.alpha(Theme.colors.bright_foreground, 0.2)
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * slider.ratio
        height: 6
        radius: 3
        color: slider.muted ? Theme.colors.red : Theme.colors.accent
    }

    Rectangle {
        width: 14
        height: 14
        radius: 7
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(parent.width - width, (parent.width * slider.ratio) - (width / 2)))
        color: Theme.colors.bright_foreground
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: function (mouse) {
            slider.moved(Math.round((mouse.x / width) * 100));
        }
        onPositionChanged: function (mouse) {
            if (pressed) {
                slider.moved(Math.round((mouse.x / width) * 100));
            }
        }
    }
}
