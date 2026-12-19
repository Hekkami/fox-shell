// Wayland layer-shell overlay window that positions and stacks active
// NotificationCard items centered horizontally below the top bar.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: popup

    required property var notificationModel

    readonly property int topOffset: 48

    readonly property int notifCount: {
        if (!notificationModel)
            return 0;
        if (notificationModel.count !== undefined)
            return notificationModel.count;
        if (notificationModel.length !== undefined)
            return notificationModel.length;
        if (notificationModel.values && notificationModel.values.length !== undefined)
            return notificationModel.values.length;
        return 0;
    }

    anchors {
        top: true
    }

    margins {
        top: topOffset
    }

    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    implicitWidth: 340
    implicitHeight: notifCount > 0 ? Math.max(80, notifColumn.implicitHeight) : 1
    visible: notifCount > 0

    ColumnLayout {
        id: notifColumn
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        spacing: 8

        Repeater {
            model: popup.notificationModel

            delegate: NotificationCard {
                required property var modelData
                Layout.fillWidth: true
                notificationData: modelData
            }
        }
    }
}
