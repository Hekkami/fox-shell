import QtQuick
import QtQuick.Layouts
import "./components"
import "./services"
import "../Theme"

Rectangle {
    id: audioWidget

    property bool menuOpen: false
    property string openDropdown: ""

    signal toggleRequested
    signal popupDismissed

    onMenuOpenChanged: {
        if (!menuOpen) {
            openDropdown = "";
        }
    }

    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14
    radius: 12
    color: audioMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.55)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: {
                const muted = AudioService.isMuted(AudioService.sink);
                const percent = AudioService.percentOf(AudioService.sink);
                if (muted || percent <= 0) {
                    return "\uf026";
                }
                if (percent < 50) {
                    return "\uf027";
                }
                return "\uf028";
            }
            color: {
                const muted = AudioService.isMuted(AudioService.sink);
                const percent = AudioService.percentOf(AudioService.sink);
                if (muted || percent <= 0) {
                    return Theme.colors.red;
                }
                if (percent < 20) {
                    return Theme.colors.yellow;
                }
                return Theme.colors.bright_foreground;
            }
            font.pixelSize: Theme.fontSize
            font.family: Theme.iconFontFamily
        }
    }

    MouseArea {
        id: audioMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: audioWidget.toggleRequested()
        onWheel: function (wheel) {
            AudioService.changeVolume(AudioService.sink, wheel.angleDelta.y > 0 ? 5 : -5);
        }
    }

    PopupPanel {
        open: audioWidget.menuOpen
        onDismissRequested: audioWidget.popupDismissed()

        AudioSection {
            node: AudioService.sink
            nodes: AudioService.sinks
            title: "Output"
            iconHigh: "\uf028"
            iconLow: "\uf027"
            iconMuted: "\uf026"
            dropdownOpen: audioWidget.openDropdown === "output"
            onDropdownToggled: audioWidget.openDropdown = audioWidget.openDropdown === "output" ? "" : "output"
            onDeviceSelected: function (node) {
                AudioService.selectSink(node);
                audioWidget.openDropdown = "";
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Qt.alpha(Theme.colors.bright_foreground, 0.18)
        }

        AudioSection {
            node: AudioService.source
            nodes: AudioService.sources
            title: "Input"
            iconHigh: "\uf130"
            iconMuted: "\uf131"
            warnWhenZero: false
            dropdownOpen: audioWidget.openDropdown === "input"
            onDropdownToggled: audioWidget.openDropdown = audioWidget.openDropdown === "input" ? "" : "input"
            onDeviceSelected: function (node) {
                AudioService.selectSource(node);
                audioWidget.openDropdown = "";
            }
        }
    }
}
