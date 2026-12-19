import Quickshell
import QtQuick
import QtQuick.Layouts
import "../Theme"

Scope {
    id: barScope

    // "none" | "media" | "audio" | "network" | "bluetooth"
    property string activePopup: "none"

    function togglePopup(target: string): void {
        activePopup = (activePopup === target) ? "none" : target;
    }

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
                width: Math.min(parent.width - 24, 720)
                implicitHeight: bar.implicitHeight
                bottomLeftRadius: 12
                bottomRightRadius: 12

                color: Qt.alpha(Theme.colors.background, 0.9)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 24
                    anchors.rightMargin: 24
                    spacing: 8

                    WorkspacesWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                    }

                    MediaWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                        Layout.maximumWidth: 110
                        menuOpen: barScope.activePopup === "media"
                        onToggleRequested: barScope.togglePopup("media")
                        onPopupDismissed: barScope.activePopup = "none"
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    AudioWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                        menuOpen: barScope.activePopup === "audio"
                        onToggleRequested: barScope.togglePopup("audio")
                        onPopupDismissed: barScope.activePopup = "none"
                    }

                    NetworkWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                        menuOpen: barScope.activePopup === "network"
                        onToggleRequested: barScope.togglePopup("network")
                        onPopupDismissed: barScope.activePopup = "none"
                    }

                    BluetoothWidget {
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                        menuOpen: barScope.activePopup === "bluetooth"
                        onToggleRequested: barScope.togglePopup("bluetooth")
                        onPopupDismissed: barScope.activePopup = "none"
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
