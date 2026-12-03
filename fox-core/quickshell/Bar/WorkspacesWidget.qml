import Quickshell
import Quickshell.Hyprland
import QtQuick
import "../Theme"

Rectangle {
    id: root
    readonly property var activeWs: Hyprland.focusedWorkspace

    visible: activeWs !== null
    implicitHeight: 22
    implicitWidth: 60
    radius: implicitHeight / 2
    color: Theme.colors.primary

    Text {
        anchors.centerIn: parent
        text: root.activeWs ? root.activeWs.id : ""
        color: Theme.colors.primary_fg
        font.pixelSize: Theme.fontSize
        font.weight: 600
        font.family: Theme.fontFamily
        font.features: {
            "tnum": 1
        }
    }
}
