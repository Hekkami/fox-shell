import QtQuick
import QtQuick.Layouts
import "../../Theme"
import "../../components"

ColumnLayout {
    id: dropdown

    property var entries: []
    property bool open: false
    property string fallbackText: "Default"

    signal toggleRequested
    signal picked(int index)

    readonly property int maxVisibleRows: 3
    readonly property int rowHeight: 28
    readonly property string currentText: {
        const active = entries.find(e => e.active);
        return active ? active.label : fallbackText;
    }

    Layout.fillWidth: true
    spacing: 4
    visible: entries.length > 0

    Rectangle {
        Layout.fillWidth: true
        height: 30
        radius: 8
        color: triggerMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.85) : Qt.alpha(Theme.colors.lighter_background, 0.55)
        border.width: 1
        border.color: dropdown.open ? Theme.colors.accent : Qt.alpha(Theme.colors.bright_foreground, 0.2)

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 10
                rightMargin: 10
            }
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: dropdown.currentText
                color: Theme.colors.bright_foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                elide: Text.ElideRight
            }

            Text {
                text: dropdown.open ? "\uf077" : "\uf078"
                color: Theme.colors.bright_foreground
                font.pixelSize: Theme.fontSize
                font.family: Theme.iconFontFamily
            }
        }

        MouseArea {
            id: triggerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: dropdown.toggleRequested()
        }
    }

    Rectangle {
        visible: dropdown.open
        Layout.fillWidth: true
        implicitHeight: flick.height + 8
        radius: 8
        color: Qt.alpha(Theme.colors.background, 0.98)
        border.width: 1
        border.color: Qt.alpha(Theme.colors.bright_foreground, 0.25)

        Flickable {
            id: flick
            ScrollHint {
                target: flick
            }
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 4
            }
            height: {
                const rows = Math.min(dropdown.maxVisibleRows, dropdown.entries.length);
                return rows * dropdown.rowHeight + Math.max(0, rows - 1) * 2;
            }
            contentHeight: rowsColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: rowsColumn
                width: parent.width
                spacing: 2

                Repeater {
                    model: dropdown.entries

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        height: dropdown.rowHeight
                        radius: 6
                        color: modelData.active ? Qt.alpha(Theme.colors.accent, 0.2) : (rowMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.65) : "transparent")

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 8
                                rightMargin: 8
                            }
                            spacing: 6

                            Text {
                                text: modelData.active ? "\uf00c" : "\uf111"
                                color: modelData.active ? Theme.colors.bright_green : Theme.colors.bright_foreground
                                font.pixelSize: Theme.fontSize
                                font.family: Theme.iconFontFamily
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData.label
                                color: Theme.colors.bright_foreground
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                font.bold: modelData.active
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: dropdown.picked(index)
                        }
                    }
                }
            }
        }
    }
}
