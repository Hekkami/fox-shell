import QtQuick
import "./components"
import "./services"

Item {
    id: root

    readonly property alias notifications: service.notifications

    NotificationService {
        id: service
    }

    NotificationPopup {
        notificationModel: service.notifications
    }

    function dismissAll(): void {
        service.dismissAll();
    }
}
