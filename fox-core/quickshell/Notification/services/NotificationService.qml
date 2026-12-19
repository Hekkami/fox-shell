import QtQuick
import Quickshell.Services.Notifications

Item {
    id: root

    readonly property alias notifications: server.trackedNotifications

    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        actionsSupported: false
        keepOnReload: true
    }

    Connections {
        target: server

        function onNotification(notif): void {
            notif.tracked = true;
        }
    }

    function dismissAll(): void {
        const list = server.trackedNotifications.values;
        for (let i = list.length - 1; i >= 0; i--) {
            list[i].dismiss();
        }
    }
}
