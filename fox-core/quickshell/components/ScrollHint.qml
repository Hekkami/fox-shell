import QtQuick
import "../Theme"

Rectangle {
    required property Flickable target

    parent: target
    anchors.right: parent.right
    y: target.visibleArea.yPosition * target.height
    z: 1
    width: 4
    radius: 2
    height: target.visibleArea.heightRatio * target.height
    visible: target.contentHeight > target.height
    color: Qt.alpha(Theme.colors.bright_foreground, 0.5)
}
