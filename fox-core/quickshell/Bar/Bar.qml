import Quickshell
import QtQuick
import QtQuick.Layouts
import "../Theme"

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: 36
            exclusiveZone: implicitHeight
            color: "transparent"

            Rectangle {
                id: island
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                width: Math.min(parent.width - 24, 540)
                implicitHeight: bar.implicitHeight
                bottomLeftRadius: 12
                bottomRightRadius: 12

                color: Qt.alpha(Theme.colors.background, 0.9)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 24
                    anchors.rightMargin: 24
                    spacing: 0

                    WorkspacesWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    BatteryWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                    }
                }

                ClockWidget {
                    anchors.centerIn: parent
                }
            }
        }
    }
}
