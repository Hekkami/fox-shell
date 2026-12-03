import QtQuick
import "../Theme"

Text {
    color: Theme.colors.bright_foreground
    font.pixelSize: Theme.fontSize
    font.weight: 500
    font.family: Theme.fontFamily
    font.features: ({
            "tnum": 1
        })
    text: TimeService.time
}
