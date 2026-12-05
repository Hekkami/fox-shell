import QtQuick
import QtQuick.Layouts
import "../../Theme"

Rectangle {
    id: card

    property string label: ""
    property string iconText: ""
    property string shortcut: ""
    property bool selected: false

    signal triggered
    signal hovered

    implicitWidth: 132
    implicitHeight: 144
    radius: 12
    color: selected ? Theme.colors.selection : Qt.alpha(Theme.colors.background, 0.9)
    border.width: selected ? 2 : 1
    border.color: selected ? Theme.colors.accent : Theme.colors.lighter_background

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 8

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: card.iconText
            color: card.selected ? Theme.colors.accent : Theme.colors.foreground
            font.family: Theme.iconFontFamily
            font.pixelSize: 32
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: card.label
            color: card.selected ? Theme.colors.bright_foreground : Theme.colors.foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "[" + card.shortcut + "]"
            color: card.selected ? Theme.colors.accent : Theme.colors.muted_fg
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: card.hovered()
        onClicked: card.triggered()
    }
}
