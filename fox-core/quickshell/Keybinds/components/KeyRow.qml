import QtQuick
import QtQuick.Layouts
import "../../Theme"

Rectangle {
    id: row

    property var itemData: ({})
    property bool selected: false

    signal hovered
    signal clicked

    implicitHeight: 34
    radius: 8
    color: selected ? Theme.colors.selection : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Text {
            Layout.fillWidth: true
            text: row.itemData.description || ""
            color: row.selected ? Theme.colors.bright_foreground : Theme.colors.foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
            elide: Text.ElideRight
        }

        Text {
            text: row.itemData.keys || ""
            color: Theme.colors.muted_fg
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 3
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: row.hovered()
        onClicked: row.clicked()
    }
}
