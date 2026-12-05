import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../Theme"

Rectangle {
    id: row

    property var itemData: ({})
    property bool selected: false

    signal clicked
    signal hovered

    readonly property string rawIcon: row.itemData.icon || ""
    readonly property string resolvedIcon: {
        if (!rawIcon)
            return "";
        if (rawIcon.startsWith("/") || rawIcon.startsWith("file://"))
            return rawIcon;
        return Quickshell.iconPath(rawIcon, true);
    }

    implicitHeight: 46
    radius: 8
    color: selected ? Theme.colors.selection : (mouseArea.containsMouse ? Theme.colors.lighter_background : "transparent")

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Item {
            implicitWidth: 24
            implicitHeight: 24
            Layout.alignment: Qt.AlignVCenter

            IconImage {
                id: iconImg
                anchors.fill: parent
                source: row.resolvedIcon
                visible: status === Image.Ready
            }

            Text {
                anchors.centerIn: parent
                visible: iconImg.status !== Image.Ready
                text: "\uf0bd"
                color: Theme.colors.muted_fg
                font.family: Theme.iconFontFamily
                font.pixelSize: Theme.fontSize
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text: row.itemData.name || ""
                color: row.selected ? Theme.colors.bright_foreground : Theme.colors.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
                font.bold: row.selected
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                visible: (row.itemData.subtitle || "").length > 0
                text: row.itemData.subtitle || ""
                color: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 4
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onEntered: row.hovered()
        onClicked: row.clicked()
    }
}
