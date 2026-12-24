import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Wayland
import "../Theme"

PanelWindow {
    id: panel

    property bool open: false
    property int selectedIndex: 0

    property var provider: null
    property string placeholder: ""
    property string emptyText: ""
    property string noMatchText: "No matches"
    property string hint: ""
    property Component delegate: null

    readonly property var results: (panel.provider && panel.provider.results) || []

    function select(index) {
        panel.selectedIndex = index;
    }

    function activateIndex(index, alternate) {
        if (index < 0 || index >= panel.results.length) {
            return;
        }
        panel.selectedIndex = index;
        const item = panel.results[index];
        if (alternate && typeof panel.provider.activateAlternate === "function") {
            panel.provider.activateAlternate(item);
        } else {
            panel.provider.activate(item);
        }
        panel.open = false;
    }

    function move(step) {
        const count = panel.results.length;
        if (count === 0) {
            return;
        }
        panel.selectedIndex = (panel.selectedIndex + step + count) % count;
        resultsList.positionViewAtIndex(panel.selectedIndex, ListView.Contain);
    }

    function removeSelected() {
        if (!panel.provider || typeof panel.provider.remove !== "function")
            return;
        const item = panel.results[panel.selectedIndex];
        if (item) {
            panel.provider.remove(item);
        }
    }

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

    Binding {
        target: panel.provider
        property: "query"
        value: searchField.text
        when: panel.provider !== null
    }

    Connections {
        target: panel.provider
        function onResultsChanged() {
            panel.selectedIndex = Math.min(panel.selectedIndex, panel.results.length - 1);
        }
    }

    onOpenChanged: {
        if (open) {
            searchField.text = "";
            selectedIndex = 0;
            if (provider && typeof provider.refresh === "function") {
                provider.refresh();
            }
            searchField.forceActiveFocus();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: panel.open = false
    }

    Rectangle {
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
                placeholderText: panel.placeholder
                color: Theme.colors.foreground
                placeholderTextColor: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                focus: true

                background: Rectangle {
                    color: "transparent"
                }

                Keys.onEscapePressed: panel.open = false
                Keys.onDownPressed: panel.move(1)
                Keys.onUpPressed: panel.move(-1)
                Keys.onDeletePressed: panel.removeSelected()
                Keys.onReturnPressed: event => panel.activateIndex(panel.selectedIndex, event.modifiers & Qt.ShiftModifier)
                Keys.onEnterPressed: event => panel.activateIndex(panel.selectedIndex, event.modifiers & Qt.ShiftModifier)
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: resultsList
                    ScrollHint {
                        target: resultsList
                    }
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    model: panel.results
                    delegate: panel.delegate
                }

                Text {
                    anchors.centerIn: parent
                    visible: resultsList.count === 0 && text !== ""
                    text: searchField.text === "" ? panel.emptyText : panel.noMatchText
                    color: Theme.colors.muted_fg
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }
            }

            Text {
                Layout.fillWidth: true
                visible: panel.hint !== ""
                text: panel.hint
                color: Theme.colors.muted_fg
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 5
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
