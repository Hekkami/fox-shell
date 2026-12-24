import QtQuick
import QtQuick.Layouts
import "../services"
import "../../Theme"

ColumnLayout {
    id: section

    property var node: null
    property var nodes: []
    property string title: ""
    property string iconHigh: ""
    property string iconLow: iconHigh
    property string iconMuted: ""
    property bool warnWhenZero: true
    property bool dropdownOpen: false

    signal dropdownToggled
    signal deviceSelected(var node)

    readonly property int percent: AudioService.percentOf(node)
    readonly property bool muted: AudioService.isMuted(node)
    readonly property bool alarm: muted || (warnWhenZero && percent <= 0)
    readonly property string currentIcon: {
        if (alarm) {
            return iconMuted;
        }
        if (percent < 50) {
            return iconLow;
        }
        return iconHigh;
    }
    readonly property color iconColor: {
        if (alarm) {
            return Theme.colors.red;
        }
        if (warnWhenZero && percent < 20) {
            return Theme.colors.yellow;
        }
        return Theme.colors.bright_foreground;
    }

    Layout.fillWidth: true
    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: section.currentIcon
            color: section.iconColor
            font.pixelSize: Theme.fontSize
            font.family: Theme.iconFontFamily
        }

        Text {
            Layout.fillWidth: true
            text: section.title
            color: Theme.colors.bright_foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Text {
            text: section.muted ? "Muted" : `${section.percent}%`
            color: section.muted ? Theme.colors.red : Theme.colors.bright_foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.features: ({
                    "tnum": 1
                })
        }

        Rectangle {
            width: 26
            height: 22
            radius: 6
            color: section.muted ? Qt.alpha(Theme.colors.red, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.7)

            Text {
                anchors.centerIn: parent
                text: section.muted ? section.iconMuted : section.iconHigh
                color: section.muted ? Theme.colors.red : Theme.colors.bright_foreground
                font.pixelSize: Theme.fontSize
                font.family: Theme.iconFontFamily
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: AudioService.toggleMute(section.node)
            }
        }
    }

    VolumeSlider {
        Layout.fillWidth: true
        value: section.percent
        muted: section.muted
        onMoved: function (percent) {
            AudioService.setVolume(section.node, percent);
        }
    }

    DeviceDropdown {
        entries: section.nodes.map(n => ({
                    "label": AudioService.labelOf(n),
                    "active": n === section.node
                }))
        open: section.dropdownOpen
        onToggleRequested: section.dropdownToggled()
        onPicked: function (index) {
            section.deviceSelected(section.nodes[index]);
        }
    }
}
