import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../Theme"

Rectangle {
    id: row

    property var itemData: ({})
    property bool selected: false

    signal clicked
    signal hovered

    readonly property bool isImage: row.itemData.isImage === true
    readonly property string thumbDir: `${Quickshell.env("XDG_RUNTIME_DIR")}/fox-clipboard`

    implicitHeight: 50
    radius: 8
    color: selected ? Theme.colors.selection : (mouseArea.containsMouse ? Theme.colors.lighter_background : "transparent")

    Process {
        command: ["sh", "-c", "mkdir -p \"$1\" && { [ -s \"$1/$2\" ] || cliphist decode \"$2\" > \"$1/$2\"; }", "sh", row.thumbDir, row.itemData.id || ""]
        running: row.isImage
        onExited: exitCode => {
            if (exitCode === 0) {
                thumb.source = `file://${row.thumbDir}/${row.itemData.id}`;
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Item {
            implicitWidth: 34
            implicitHeight: 34
            Layout.alignment: Qt.AlignVCenter

            Image {
                id: thumb
                anchors.fill: parent
                visible: row.isImage && status === Image.Ready
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 68
                sourceSize.height: 68
            }

            Text {
                anchors.centerIn: parent
                visible: !thumb.visible
                text: row.isImage ? "\uf03e" : "\uf0ea"
                color: Theme.colors.muted_fg
                font.family: Theme.iconFontFamily
                font.pixelSize: Theme.fontSize
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text: row.isImage ? "Image" : (row.itemData.preview || "")
                color: row.selected ? Theme.colors.bright_foreground : Theme.colors.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
                font.bold: row.selected
                elide: Text.ElideRight
                maximumLineCount: 1
                Layout.fillWidth: true
            }

            Text {
                visible: row.isImage
                text: row.itemData.imageInfo || ""
                color: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 4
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
