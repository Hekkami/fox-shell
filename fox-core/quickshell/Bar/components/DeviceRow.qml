import QtQuick
import QtQuick.Layouts
import "../../Theme"

Rectangle {
    id: row

    required property var item
    property bool busy: false
    property bool working: false
    property bool isWifi: false

    signal activated
    signal pairRequested
    signal forgetRequested

    Layout.fillWidth: true
    height: 40
    radius: 8
    color: working ? Qt.alpha(Theme.colors.accent, 0.15) : (rowMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.7) : "transparent")

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: !row.busy
        cursorShape: Qt.PointingHandCursor
        onClicked: row.activated()
    }

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 8
            rightMargin: 8
        }
        spacing: 8

        Rectangle {
            width: 24
            height: 24
            radius: 12
            color: row.working ? Qt.alpha(Theme.colors.accent, 0.3) : (row.item.connected ? Theme.colors.accent : Qt.alpha(Theme.colors.muted_fg, 0.2))

            Text {
                anchors.centerIn: parent
                text: row.working ? "…" : (row.item.connected ? "✓" : "•")
                color: row.working ? Theme.colors.accent : (row.item.connected ? Theme.colors.background : Theme.colors.muted_fg)
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
                Layout.fillWidth: true
                text: row.item.name
                color: Theme.colors.bright_foreground
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: row.item.connected || row.working
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: row.item.detail
                color: row.working ? Theme.colors.accent : Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }

        LabelButton {
            visible: !row.isWifi && !row.item.paired
            Layout.preferredWidth: 58
            text: row.working ? "…" : "Pair"
            fill: Theme.colors.accent
            hoverFill: Qt.alpha(Theme.colors.accent, 0.85)
            textColor: Theme.colors.background
            bold: true
            active: !row.busy
            onClicked: row.pairRequested()
        }

        LabelButton {
            visible: row.item.paired
            Layout.preferredWidth: 46
            text: row.working ? "…" : "Forget"
            hoverFill: Qt.alpha(Theme.colors.red, 0.35)
            active: !row.busy
            onClicked: row.forgetRequested()
        }
    }
}
