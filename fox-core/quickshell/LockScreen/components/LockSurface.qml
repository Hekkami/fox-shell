import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Theme"

WlSessionLockSurface {
    id: surface

    property bool authenticating: false
    property string errorMessage: ""
    property bool isPrimary: true

    signal passwordSubmitted(string password)

    color: Theme.colors.darker_background

    Image {
        id: lockWallpaper
        anchors.fill: parent
        source: "file://" + Quickshell.env("HOME") + "/.cache/fox-themes/lock-wallpaper.png"
        fillMode: Image.PreserveAspectCrop
        cache: false
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.colors.darker_background, 0.35)
    }

    Component.onCompleted: {
        if (isPrimary)
            lockCard.focusInput();
    }

    onIsPrimaryChanged: {
        if (isPrimary)
            lockCard.focusInput();
    }

    LockCard {
        id: lockCard
        anchors.centerIn: parent
        visible: surface.isPrimary
        activeScreen: surface.isPrimary
        authenticating: surface.authenticating
        errorMessage: surface.errorMessage
        onPasswordSubmitted: pwd => surface.passwordSubmitted(pwd)
    }
}
