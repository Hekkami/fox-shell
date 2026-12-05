import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../Theme"
import "./providers"
import "./components"

PanelWindow {
    id: launcherWindow

    property bool open: true
    property int selectedIndex: 0

    visible: open
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    AppProvider {
        id: appProvider
        query: searchField.text
    }

    Connections {
        target: appProvider
        function onResultsChanged() {
            launcherWindow.selectedIndex = 0;
        }
    }

    onOpenChanged: {
        if (open) {
            searchField.text = "";
            selectedIndex = 0;
            searchField.forceActiveFocus();
        }
    }

    function launchSelected() {
        const list = appProvider.results || [];
        if (list.length === 0)
            return;
        const idx = Math.max(0, Math.min(selectedIndex, list.length - 1));
        appProvider.activate(list[idx]);
        launcherWindow.open = false;
    }

    MouseArea {
        anchors.fill: parent
        onClicked: launcherWindow.open = false
    }

    Rectangle {
        id: modalCard
        width: 620
        height: 420
        anchors.centerIn: parent
        radius: 12
        color: Qt.alpha(Theme.colors.background, 0.95)
        border.color: Theme.colors.lighter_background
        border.width: 1

        MouseArea {
            anchors.fill: parent
            propagateComposedEvents: false
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            TextField {
                id: searchField
                Layout.fillWidth: true
                implicitHeight: 40
                leftPadding: 14
                rightPadding: 14
                placeholderText: "Search for apps..."
                color: Theme.colors.foreground
                placeholderTextColor: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                focus: true

                background: Rectangle {
                    color: "transparent"
                }

                Keys.onEscapePressed: {
                    launcherWindow.open = false;
                }

                Keys.onDownPressed: {
                    const count = (appProvider.results || []).length;
                    if (count > 0) {
                        launcherWindow.selectedIndex = (launcherWindow.selectedIndex + 1) % count;
                        resultsList.positionViewAtIndex(launcherWindow.selectedIndex, ListView.Contain);
                    }
                }

                Keys.onUpPressed: {
                    const count = (appProvider.results || []).length;
                    if (count > 0) {
                        launcherWindow.selectedIndex = (launcherWindow.selectedIndex - 1 + count) % count;
                        resultsList.positionViewAtIndex(launcherWindow.selectedIndex, ListView.Contain);
                    }
                }

                Keys.onReturnPressed: launcherWindow.launchSelected()
                Keys.onEnterPressed: launcherWindow.launchSelected()
            }

            ListView {
                id: resultsList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 4
                model: appProvider.results

                delegate: ResultRow {
                    width: resultsList.width
                    itemData: modelData
                    selected: index === launcherWindow.selectedIndex
                    onHovered: launcherWindow.selectedIndex = index
                    onClicked: {
                        launcherWindow.selectedIndex = index;
                        launcherWindow.launchSelected();
                    }
                }
            }
        }
    }
}
