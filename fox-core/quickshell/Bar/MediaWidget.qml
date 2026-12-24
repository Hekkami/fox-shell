import QtQuick
import QtQuick.Layouts
import "./components"
import "./services"
import "../Theme"

Rectangle {
    id: mediaWidget

    property bool menuOpen: false

    readonly property string displayText: {
        if (!MediaService.hasPlayer) {
            return "No media";
        }
        if (MediaService.title !== "") {
            return MediaService.title;
        }
        if (MediaService.artist !== "") {
            return MediaService.artist;
        }
        if (MediaService.playerName !== "") {
            return MediaService.playerName;
        }
        return "Playing";
    }

    readonly property int maxViewportWidth: 130
    readonly property int measuredWidth: Math.ceil(marqueeMetrics.advanceWidth)
    readonly property int renderedTextWidth: Math.ceil(primaryText.implicitWidth)
    readonly property int fullTextWidth: Math.max(measuredWidth, renderedTextWidth)
    readonly property int loopGap: 28
    readonly property int viewportWidth: Math.max(44, Math.min(maxViewportWidth, fullTextWidth))
    readonly property bool needsScroll: MediaService.hasPlayer && fullTextWidth > viewportWidth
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

    onDisplayTextChanged: refreshMarquee()
    onNeedsScrollChanged: refreshMarquee()
    onCycleDistanceChanged: refreshMarquee()
    onVisibleChanged: refreshMarquee()
    Component.onCompleted: refreshMarquee()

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
            opacity: MediaService.hasPlayer ? 1.0 : 0.45

            Text {
                anchors.centerIn: parent
                text: MediaService.isPlaying ? "\uf04c" : "\uf04b"
                color: MediaService.isPlaying ? Theme.colors.bright_green : Theme.colors.bright_foreground
                font.pixelSize: Theme.fontSize
                font.family: Theme.iconFontFamily
            }

            MouseArea {
                id: playIconMouse
                anchors.fill: parent
                enabled: MediaService.hasPlayer
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: MediaService.playPause()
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
                    color: MediaService.hasPlayer ? Theme.colors.bright_foreground : Qt.alpha(Theme.colors.bright_foreground, 0.65)
                    font.pixelSize: Theme.fontSize
                    font.family: Theme.fontFamily
                }

                Text {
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
                    if (!MediaService.hasPlayer) {
                        return;
                    }
                    if (wheel.angleDelta.y > 0) {
                        MediaService.nextTrack();
                    } else {
                        MediaService.previousTrack();
                    }
                }
            }
        }
    }

    PopupPanel {
        open: mediaWidget.menuOpen
        onDismissRequested: mediaWidget.popupDismissed()
        contentSpacing: 8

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
                text: MediaService.hasPlayer ? (MediaService.playerName !== "" ? `Playing on: ${MediaService.playerName}` : "Active player") : "No active playback"
                color: Theme.colors.bright_foreground
                font.pixelSize: Theme.fontSize
                font.family: Theme.fontFamily
                font.bold: true
                elide: Text.ElideRight
            }
        }

        Text {
            Layout.fillWidth: true
            text: MediaService.hasPlayer ? (MediaService.title !== "" ? MediaService.title : "Untitled") : "No MPRIS media player is currently playing"
            color: MediaService.hasPlayer ? Theme.colors.bright_foreground : Qt.alpha(Theme.colors.bright_foreground, 0.7)
            font.pixelSize: Theme.fontSize
            font.family: Theme.fontFamily
            font.bold: MediaService.hasPlayer
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            visible: MediaService.hasPlayer && MediaService.artist !== ""
            text: MediaService.artist
            color: Theme.colors.bright_foreground
            font.pixelSize: Theme.fontSize
            font.family: Theme.fontFamily
            elide: Text.ElideRight
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            opacity: MediaService.hasPlayer ? 1.0 : 0.45

            MediaButton {
                icon: "\uf048"
                active: MediaService.hasPlayer
                onClicked: MediaService.previousTrack()
            }

            MediaButton {
                icon: MediaService.isPlaying ? "\uf04c" : "\uf04b"
                iconColor: MediaService.isPlaying ? Theme.colors.bright_green : Theme.colors.bright_foreground
                highlighted: true
                active: MediaService.hasPlayer
                onClicked: MediaService.playPause()
            }

            MediaButton {
                icon: "\uf051"
                active: MediaService.hasPlayer
                onClicked: MediaService.nextTrack()
            }
        }
    }
}
