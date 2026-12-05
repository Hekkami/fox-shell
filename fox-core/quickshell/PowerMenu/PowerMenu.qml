import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../Theme"
import "./components"
import "./services"

PanelWindow {
    id: powerWindow

    property bool open: false
    property int selectedIndex: 0

    readonly property var actions: [
        {
            label: "Lock",
            icon: "",
            key: "l",
            action: "lock"
        },
        {
            label: "Logout",
            icon: "",
            key: "e",
            action: "logout"
        },
        {
            label: "Suspend",
            icon: "",
            key: "s",
            action: "suspend"
        },
        {
            label: "Reboot",
            icon: "",
            key: "r",
            action: "reboot"
        },
        {
            label: "Shutdown",
            icon: "",
            key: "p",
            action: "shutdown"
        }
    ]

    visible: open
    color: Qt.alpha(Theme.colors.darker_background, 0.65)

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    PowerService {
        id: powerService
    }

    onOpenChanged: {
        if (open) {
            selectedIndex = 0;
            keyHandler.forceActiveFocus();
        }
    }

    function toggle() {
        open = !open;
    }

    function runAction(actionName) {
        powerWindow.open = false;
        if (!actionName || typeof powerService[actionName] !== "function")
            return;
        powerService[actionName]();
    }

    function activateSelected() {
        const item = actions[selectedIndex];
        if (item)
            runAction(item.action);
    }

    MouseArea {
        anchors.fill: parent
        onClicked: powerWindow.open = false
    }

    FocusScope {
        id: keyHandler
        anchors.centerIn: parent
        width: rowLayout.implicitWidth
        height: rowLayout.implicitHeight
        focus: true

        Keys.onEscapePressed: powerWindow.open = false
        Keys.onLeftPressed: powerWindow.selectedIndex = (powerWindow.selectedIndex - 1 + actions.length) % actions.length
        Keys.onRightPressed: powerWindow.selectedIndex = (powerWindow.selectedIndex + 1) % actions.length
        Keys.onReturnPressed: powerWindow.activateSelected()
        Keys.onEnterPressed: powerWindow.activateSelected()

        Keys.onPressed: event => {
            const pressed = event.text.toLowerCase();
            const idx = actions.findIndex(a => a.key === pressed);
            if (idx !== -1) {
                powerWindow.selectedIndex = idx;
                powerWindow.runAction(actions[idx].action);
                event.accepted = true;
            }
        }

        RowLayout {
            id: rowLayout
            spacing: 16

            Repeater {
                model: powerWindow.actions

                delegate: PowerAction {
                    label: modelData.label
                    iconText: modelData.icon
                    shortcut: modelData.key.toUpperCase()
                    selected: index === powerWindow.selectedIndex
                    onHovered: powerWindow.selectedIndex = index
                    onTriggered: {
                        powerWindow.selectedIndex = index;
                        powerWindow.runAction(modelData.action);
                    }
                }
            }
        }
    }
}
