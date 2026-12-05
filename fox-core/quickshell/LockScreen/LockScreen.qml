import QtQuick
import Quickshell
import Quickshell.Wayland
import "./components"
import "./services"

Scope {
    id: root

    property bool locked: false

    function lock() {
        locked = true;
    }

    PamService {
        id: pamService
        onUnlocked: {
            root.locked = false;
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: root.locked

        LockSurface {
            isPrimary: screen === Quickshell.screens[0]
            authenticating: pamService.authenticating
            errorMessage: pamService.errorMessage
            onPasswordSubmitted: pwd => pamService.unlock(pwd)
        }
    }
}
