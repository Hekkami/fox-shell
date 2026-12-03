import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../Theme"

RowLayout {
    id: root
    spacing: 6

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery !== null && battery.isLaptopBattery
    readonly property bool isCharging: hasBattery && battery.state === UPowerDeviceState.Charging
    readonly property int pct: hasBattery ? Math.round((battery.percentage ?? 0) * 100) : 0

    readonly property string icon: {
        if (!hasBattery) {
            return "\uf1e6";
        }

        if (pct === 100) {
            return isCharging ? "\udb80\udc85" : "\udb80\udc79";
        } else if (pct >= 80) {
            return isCharging ? "\udb80\udc8a" : "\udb80\udc81";
        } else if (pct >= 60) {
            return isCharging ? "\udb80\udc89" : "\udb80\udc7f";
        } else if (pct >= 40) {
            return isCharging ? "\udb80\udc88" : "\udb80\udc7d";
        } else if (pct >= 20) {
            return isCharging ? "\udb80\udc86" : "\udb80\udc7b";
        } else {
            return isCharging ? "\udb82\udc9c" : "\udb80\udc7a";
        }
    }

    Text {
        color: {
            if (!root.hasBattery) {
                return Theme.colors.bright_foreground;
            } else if (root.pct >= 60) {
                return Theme.colors.bright_green;
            } else if (root.pct >= 40) {
                return Theme.colors.yellow;
            } else if (root.pct >= 20) {
                return Theme.colors.orange;
            } else {
                return Theme.colors.red;
            }
        }
        font.pixelSize: Theme.fontSize
        font.family: Theme.iconFontFamily
        text: root.icon
    }

    Text {
        visible: root.hasBattery
        color: Theme.colors.bright_foreground
        font.pixelSize: Theme.fontSize
        font.family: Theme.fontFamily
        font.features: ({
                "tnum": 1
            })
        text: `${root.pct}%`
    }
}
