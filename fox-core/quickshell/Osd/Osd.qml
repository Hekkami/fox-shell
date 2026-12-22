import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import "../Theme"

PanelWindow {
    id: osd

    property string kind: "volume"
    property real value: 0
    property bool muted: false
    property bool shown: false

    function show(newKind, newValue, newMuted) {
        osd.kind = newKind;
        osd.value = Math.max(0, Math.min(1, newValue));
        osd.muted = newMuted;
        osd.shown = true;
        hideTimer.restart();
    }

    visible: card.opacity > 0
    color: "transparent"

    anchors {
        bottom: true
    }

    margins {
        bottom: 90
    }

    implicitWidth: 320
    implicitHeight: 64

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.shown = false
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 14
        color: Qt.alpha(Theme.colors.background, 0.95)
        border.color: Theme.colors.lighter_background
        border.width: 1
        opacity: osd.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 140
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            Text {
                Layout.preferredWidth: 26
                horizontalAlignment: Text.AlignHCenter
                text: osd.kind === "brightness" ? "\uf185" : osd.kind === "mic" ? (osd.muted ? "\uf131" : "\uf130") : osd.muted ? "\uf026" : osd.value < 0.5 ? "\uf027" : "\uf028"
                color: osd.muted ? Theme.colors.muted_fg : Theme.colors.primary
                font.family: Theme.iconFontFamily
                font.pixelSize: 22
            }

            Rectangle {
                id: track
                Layout.fillWidth: true
                Layout.preferredHeight: 6
                Layout.alignment: Qt.AlignVCenter
                radius: 3
                color: Theme.colors.lighter_background

                Rectangle {
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                    }
                    width: track.width * osd.value
                    radius: 3
                    color: osd.muted ? Theme.colors.muted_fg : Theme.colors.primary

                    Behavior on width {
                        NumberAnimation {
                            duration: 90
                        }
                    }
                }
            }

            Text {
                Layout.preferredWidth: 44
                horizontalAlignment: Text.AlignRight
                text: osd.muted && osd.kind !== "brightness" ? "Mute" : Math.round(osd.value * 100) + "%"
                color: Theme.colors.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
