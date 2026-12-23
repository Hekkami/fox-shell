import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import "../../Theme"

PanelWindow {
    id: panel

    property bool open: false
    property int cardWidth: 340
    property int contentSpacing: 12
    default property alias content: contentColumn.data

    signal dismissRequested

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: 44
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: open

    MouseArea {
        anchors.fill: parent
        onClicked: panel.dismissRequested()
    }

    Rectangle {
        id: card
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.top
        }
        width: panel.cardWidth
        implicitHeight: contentColumn.implicitHeight + 24
        radius: 16
        color: Qt.alpha(Theme.colors.background, 0.95)
        border.width: 1
        border.color: Theme.colors.lighter_background

        MouseArea {
            anchors.fill: parent
            propagateComposedEvents: false
        }

        ColumnLayout {
            id: contentColumn
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 12
            }
            spacing: panel.contentSpacing
        }
    }
}
