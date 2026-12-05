import QtQuick
import Quickshell
import Quickshell.Services.Pam

Item {
    id: root

    property bool authenticating: false
    property string errorMessage: ""

    signal unlocked

    function unlock(password) {
        if (authenticating || password.length === 0) {
            return;
        }

        errorMessage = "";
        authenticating = true;
        pam.responseRequired ? pam.respond(password) : pam.start();
        pendingPassword = password;
    }

    property string pendingPassword: ""

    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (this.responseRequired) {
                if (root.pendingPassword.length > 0) {
                    const pwd = root.pendingPassword;
                    root.pendingPassword = "";
                    this.respond(pwd);
                }
            }
        }

        onCompleted: result => {
            root.authenticating = false;
            root.pendingPassword = "";

            if (result === PamResult.Success) {
                root.errorMessage = "";
                root.unlocked();
            } else {
                root.errorMessage = "Incorrect password";
            }
        }
    }
}
