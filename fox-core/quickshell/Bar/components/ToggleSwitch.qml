import QtQuick
import "../../Theme"

Rectangle {
    id: toggle

    property bool checked: false
    property bool active: true

    signal clicked

    width: 38
    height: 22
    radius: 11
    color: checked ? Theme.colors.accent : Qt.alpha(Theme.colors.muted_fg, 0.3)

    Rectangle {
        width: 16
        height: 16
        radius: 8
        y: 3
        x: toggle.checked ? 19 : 3
        color: toggle.checked ? Theme.colors.background : Theme.colors.bright_foreground

        Behavior on x {
            NumberAnimation {
                duration: 120
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: toggle.active
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.clicked()
    }
}
