import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "./services"
import "../Theme"

Rectangle {
    id: mediaWidget

    property bool menuOpen: false

    readonly property string safeTitle: mediaService.title ? String(mediaService.title) : ""
    readonly property string safeArtist: mediaService.artist ? String(mediaService.artist) : ""
    readonly property string safePlayer: mediaService.playerName ? String(mediaService.playerName) : ""
    readonly property string safeError: mediaService.lastError ? String(mediaService.lastError) : ""

    readonly property string displayText: {
        if (!mediaService.hasPlayer)
            return "No media";
        if (safeTitle !== "")
            return safeTitle;
        if (safeArtist !== "")
            return safeArtist;
        if (safePlayer !== "")
            return safePlayer;
        return "Playing";
    }

    readonly property int maxViewportWidth: 130
    readonly property int measuredWidth: Math.ceil(marqueeMetrics.advanceWidth)
    readonly property int renderedTextWidth: Math.ceil(primaryText.implicitWidth)
    readonly property int fullTextWidth: Math.max(measuredWidth, renderedTextWidth)
    readonly property int loopGap: 28
    readonly property int viewportWidth: Math.max(44, Math.min(maxViewportWidth, fullTextWidth))
    readonly property bool needsScroll: Boolean(mediaService.hasPlayer) && fullTextWidth > viewportWidth
    readonly property int cycleDistance: Math.max(1, fullTextWidth + loopGap)
    readonly property int totalWidgetWidth: 8 + 18 + 6 + viewportWidth + 8

    signal toggleRequested
    signal popupDismissed

    function refreshMarquee(): void {
        circularLoop.stop();
        marqueeTrack.x = 0;
        if (mediaWidget.visible && mediaWidget.needsScroll && !infoAreaMouse.containsMouse) {
            circularLoop.start();
        }
    }

    onMenuOpenChanged: {
        if (menuOpen) {
            mediaService.refresh();
        }
    }

    onDisplayTextChanged: refreshMarquee()
    onNeedsScrollChanged: refreshMarquee()
    onCycleDistanceChanged: refreshMarquee()
    onVisibleChanged: refreshMarquee()
    Component.onCompleted: refreshMarquee()

    MediaService {
        id: mediaService
    }

    visible: true
    clip: true
    implicitHeight: 24
    implicitWidth: mediaWidget.totalWidgetWidth
    width: mediaWidget.totalWidgetWidth
    Layout.preferredWidth: mediaWidget.totalWidgetWidth
    Layout.minimumWidth: mediaWidget.totalWidgetWidth
    Layout.maximumWidth: mediaWidget.totalWidgetWidth
    radius: 12
    color: (playIconMouse.containsMouse || infoAreaMouse.containsMouse) ? Qt.alpha(Theme.colors.accent, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.55)

    TextMetrics {
        id: marqueeMetrics
        font.pixelSize: Theme.fontSize
        font.family: Theme.fontFamily
        text: mediaWidget.displayText
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: 8
        spacing: 6

        Item {
            id: playIconBtn
            width: 18
            height: 20
            opacity: mediaService.hasPlayer ? 1.0 : 0.45

            Text {
                anchors.centerIn: parent
                text: mediaService.isPlaying ? "\uf04c" : "\uf04b"
                color: mediaService.isPlaying ? Theme.colors.bright_green : Theme.colors.bright_foreground
                font.pixelSize: Theme.fontSize
                font.family: Theme.iconFontFamily
            }

            MouseArea {
                id: playIconMouse
                anchors.fill: parent
                enabled: Boolean(mediaService.hasPlayer)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: mediaService.playPause()
            }
        }

        Item {
            id: infoArea
            width: mediaWidget.viewportWidth
            height: 20
            clip: true

            Item {
                id: marqueeTrack
                height: parent.height
                width: mediaWidget.needsScroll ? (mediaWidget.cycleDistance * 2) : mediaWidget.fullTextWidth
                x: 0

                Text {
                    id: primaryText
                    anchors.verticalCenter: parent.verticalCenter
                    x: 0
                    text: mediaWidget.displayText
                    color: mediaService.hasPlayer ? Theme.colors.bright_foreground : Qt.alpha(Theme.colors.bright_foreground, 0.65)
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                }

                Text {
                    id: duplicateText
                    visible: mediaWidget.needsScroll
                    anchors.verticalCenter: parent.verticalCenter
                    x: mediaWidget.cycleDistance
                    text: mediaWidget.displayText
                    color: Theme.colors.bright_foreground
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                }
            }

            SequentialAnimation {
                id: circularLoop
                loops: Animation.Infinite
                running: false

                PauseAnimation {
                    duration: 700
                }

                NumberAnimation {
                    target: marqueeTrack
                    property: "x"
                    from: 0
                    to: -mediaWidget.cycleDistance
                    duration: Math.max(2400, mediaWidget.cycleDistance * 32)
                    easing.type: Easing.Linear
                }

                PropertyAction {
                    target: marqueeTrack
                    property: "x"
                    value: 0
                }
            }

            MouseArea {
                id: infoAreaMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    circularLoop.pause();
                    marqueeTrack.x = 0;
                }
                onExited: {
                    if (mediaWidget.visible && mediaWidget.needsScroll) {
                        marqueeTrack.x = 0;
                        circularLoop.start();
                    }
                }
                onClicked: mediaWidget.toggleRequested()
                onWheel: function (wheel) {
                    if (!mediaService.hasPlayer)
                        return;
                    if (wheel.angleDelta.y > 0) {
                        mediaService.nextTrack();
                    } else {
                        mediaService.previousTrack();
                    }
                }
            }
        }
    }

    PanelWindow {
        id: mediaPopup

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        margins {
            top: 44
            bottom: 0
            left: 0
            right: 0
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        visible: mediaWidget.menuOpen

        MouseArea {
            anchors.fill: parent
            z: 0
            onClicked: mediaWidget.popupDismissed()
        }

        Rectangle {
            id: card
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.top
            }
            z: 1
            width: 340
            implicitHeight: col.implicitHeight + 24
            radius: 16
            color: Qt.alpha(Theme.colors.background, 0.94)
            border.width: 1
            border.color: Theme.colors.lighter_background

            MouseArea {
                anchors.fill: parent
                z: 0
                onClicked: function (mouse) {
                    mouse.accepted = true;
                }
            }

            ColumnLayout {
                id: col
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 12
                }
                z: 1
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "\uf001"
                        color: Theme.colors.accent
                        font.pixelSize: Theme.fontSize
                        font.family: Theme.iconFontFamily
                    }

                    Text {
                        Layout.fillWidth: true
                        text: mediaService.hasPlayer ? (mediaWidget.safePlayer !== "" ? `Playing on: ${mediaWidget.safePlayer}` : "Active player") : "No active playback"
                        color: Theme.colors.bright_foreground
                        font.pixelSize: Theme.fontSize
                        font.family: Theme.fontFamily
                        font.bold: true
                        elide: Text.ElideRight
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: mediaService.hasPlayer ? (mediaWidget.safeTitle !== "" ? mediaWidget.safeTitle : "Untitled") : "No MPRIS media player is currently playing"
                    color: mediaService.hasPlayer ? Theme.colors.bright_foreground : Qt.alpha(Theme.colors.bright_foreground, 0.7)
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                    font.bold: Boolean(mediaService.hasPlayer)
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    visible: Boolean(mediaService.hasPlayer) && mediaWidget.safeArtist !== ""
                    text: mediaWidget.safeArtist
                    color: Theme.colors.bright_foreground
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                    elide: Text.ElideRight
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    opacity: mediaService.hasPlayer ? 1.0 : 0.45

                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 8
                        color: prevMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.85) : Qt.alpha(Theme.colors.lighter_background, 0.55)

                        Text {
                            anchors.centerIn: parent
                            text: "\uf048"
                            color: Theme.colors.bright_foreground
                            font.pixelSize: Theme.fontSize
                            font.family: Theme.iconFontFamily
                        }

                        MouseArea {
                            id: prevMouse
                            anchors.fill: parent
                            enabled: Boolean(mediaService.hasPlayer)
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mediaService.previousTrack()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 8
                        color: playMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.35) : Qt.alpha(Theme.colors.lighter_background, 0.7)

                        Text {
                            anchors.centerIn: parent
                            text: mediaService.isPlaying ? "\uf04c" : "\uf04b"
                            color: mediaService.isPlaying ? Theme.colors.bright_green : Theme.colors.bright_foreground
                            font.pixelSize: Theme.fontSize
                            font.family: Theme.iconFontFamily
                        }

                        MouseArea {
                            id: playMouse
                            anchors.fill: parent
                            enabled: Boolean(mediaService.hasPlayer)
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mediaService.playPause()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 8
                        color: nextMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.85) : Qt.alpha(Theme.colors.lighter_background, 0.55)

                        Text {
                            anchors.centerIn: parent
                            text: "\uf051"
                            color: Theme.colors.bright_foreground
                            font.pixelSize: Theme.fontSize
                            font.family: Theme.iconFontFamily
                        }

                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent
                            enabled: Boolean(mediaService.hasPlayer)
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mediaService.nextTrack()
                        }
                    }
                }

                Text {
                    visible: mediaWidget.safeError !== ""
                    Layout.fillWidth: true
                    text: mediaWidget.safeError
                    color: Theme.colors.red
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                    wrapMode: Text.Wrap
                }
            }
        }
    }
}
