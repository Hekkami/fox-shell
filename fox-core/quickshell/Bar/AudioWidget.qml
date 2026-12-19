import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "./services"
import "../Theme"

Rectangle {
    id: audioWidget

    property bool menuOpen: false
    property bool sinkDropdownOpen: false
    property bool sourceDropdownOpen: false

    signal toggleRequested
    signal popupDismissed

    onMenuOpenChanged: {
        if (menuOpen) {
            audioService.refresh();
        } else {
            sinkDropdownOpen = false;
            sourceDropdownOpen = false;
        }
    }

    function _activeLabel(list, fallbackName): string {
        if (!list || list.length === 0) {
            return fallbackName ? String(fallbackName) : "Default";
        }
        const found = list.find(item => item && item.active);
        if (found && (found.label || found.name)) {
            return String(found.label || found.name);
        }
        const first = list[0];
        if (first && (first.label || first.name)) {
            return String(first.label || first.name);
        }
        return fallbackName ? String(fallbackName) : "Default";
    }

    function _dropdownHeight(list): int {
        if (!list || list.length === 0)
            return 0;
        const visibleCount = Math.min(3, list.length);
        return visibleCount * 28 + Math.max(0, visibleCount - 1) * 2;
    }

    AudioService {
        id: audioService
    }

    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14
    radius: 12
    color: audioMouse.containsMouse ? Qt.alpha(Theme.colors.accent, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.55)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: {
                if (audioService.outputMuted || audioService.outputVolume <= 0)
                    return "\uf026";
                if (audioService.outputVolume < 50)
                    return "\uf027";
                return "\uf028";
            }
            color: {
                if (audioService.outputMuted || audioService.outputVolume <= 0)
                    return Theme.colors.red;
                if (audioService.outputVolume < 20)
                    return Theme.colors.yellow;
                return Theme.colors.bright_foreground;
            }
            font.pixelSize: Theme.fontSize
            font.family: Theme.iconFontFamily
        }
    }

    MouseArea {
        id: audioMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: audioWidget.toggleRequested()
        onWheel: function (wheel) {
            const step = wheel.angleDelta.y > 0 ? 5 : -5;
            audioService.setOutputVolume(audioService.outputVolume + step);
        }
    }

    PanelWindow {
        id: audioPopup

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

        visible: audioWidget.menuOpen

        MouseArea {
            anchors.fill: parent
            z: 0
            onClicked: audioWidget.popupDismissed()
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
                spacing: 12

                // --- Output audio ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: {
                                if (audioService.outputMuted || audioService.outputVolume <= 0)
                                    return "\uf026";
                                if (audioService.outputVolume < 50)
                                    return "\uf027";
                                return "\uf028";
                            }
                            color: {
                                if (audioService.outputMuted || audioService.outputVolume <= 0)
                                    return Theme.colors.red;
                                if (audioService.outputVolume < 20)
                                    return Theme.colors.yellow;
                                return Theme.colors.bright_foreground;
                            }
                            font.pixelSize: Theme.fontSize
                            font.family: Theme.iconFontFamily
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Output"
                            color: Theme.colors.bright_foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                        }

                        Text {
                            text: audioService.outputMuted ? "Muted" : `${audioService.outputVolume}%`
                            color: audioService.outputMuted ? Theme.colors.red : Theme.colors.bright_foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.features: ({
                                    "tnum": 1
                                })
                        }

                        Rectangle {
                            width: 26
                            height: 22
                            radius: 6
                            color: audioService.outputMuted ? Qt.alpha(Theme.colors.red, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.7)

                            Text {
                                anchors.centerIn: parent
                                text: audioService.outputMuted ? "\uf026" : "\uf028"
                                color: audioService.outputMuted ? Theme.colors.red : Theme.colors.bright_foreground
                                font.pixelSize: Theme.fontSize
                                font.family: Theme.iconFontFamily
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: audioService.toggleOutputMute()
                            }
                        }
                    }

                    Item {
                        id: outSliderTrack
                        Layout.fillWidth: true
                        height: 22

                        readonly property real ratio: Math.max(0, Math.min(1, audioService.outputVolume / 100))

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 6
                            radius: 3
                            color: Qt.alpha(Theme.colors.bright_foreground, 0.2)
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width * outSliderTrack.ratio
                            height: 6
                            radius: 3
                            color: audioService.outputMuted ? Theme.colors.red : Theme.colors.accent
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            x: Math.max(0, Math.min(parent.width - width, (parent.width * outSliderTrack.ratio) - (width / 2)))
                            color: Theme.colors.bright_foreground
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onPressed: function (mouse) {
                                const pct = Math.round((mouse.x / width) * 100);
                                audioService.setOutputVolume(pct);
                            }
                            onPositionChanged: function (mouse) {
                                if (pressed) {
                                    const pct = Math.round((mouse.x / width) * 100);
                                    audioService.setOutputVolume(pct);
                                }
                            }
                        }
                    }

                    // Output device dropdown (max 3 rows + scroll)
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        visible: audioService.sinks && audioService.sinks.length > 0

                        Rectangle {
                            Layout.fillWidth: true
                            height: 30
                            radius: 8
                            color: sinkTriggerMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.85) : Qt.alpha(Theme.colors.lighter_background, 0.55)
                            border.width: 1
                            border.color: audioWidget.sinkDropdownOpen ? Theme.colors.accent : Qt.alpha(Theme.colors.bright_foreground, 0.2)

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 10
                                    rightMargin: 10
                                }
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    text: audioWidget._activeLabel(audioService.sinks, audioService.defaultSink)
                                    color: Theme.colors.bright_foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: audioWidget.sinkDropdownOpen ? "\uf077" : "\uf078"
                                    color: Theme.colors.bright_foreground
                                    font.pixelSize: Theme.fontSize
                                    font.family: Theme.iconFontFamily
                                }
                            }

                            MouseArea {
                                id: sinkTriggerMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    audioWidget.sinkDropdownOpen = !audioWidget.sinkDropdownOpen;
                                    if (audioWidget.sinkDropdownOpen)
                                        audioWidget.sourceDropdownOpen = false;
                                }
                            }
                        }

                        Rectangle {
                            visible: audioWidget.sinkDropdownOpen
                            Layout.fillWidth: true
                            implicitHeight: sinkFlick.height + 8
                            radius: 8
                            color: Qt.alpha(Theme.colors.background, 0.98)
                            border.width: 1
                            border.color: Qt.alpha(Theme.colors.bright_foreground, 0.25)

                            Flickable {
                                id: sinkFlick
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    top: parent.top
                                    margins: 4
                                }
                                height: audioWidget._dropdownHeight(audioService.sinks)
                                contentHeight: sinkListCol.implicitHeight
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds

                                ColumnLayout {
                                    id: sinkListCol
                                    width: parent.width
                                    spacing: 2

                                    Repeater {
                                        model: audioService.sinks

                                        delegate: Rectangle {
                                            required property var modelData
                                            readonly property bool isItemActive: Boolean(modelData && modelData.active)
                                            Layout.fillWidth: true
                                            height: 28
                                            radius: 6
                                            color: isItemActive ? Qt.alpha(Theme.colors.accent, 0.2) : (sinkOptMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.65) : "transparent")

                                            RowLayout {
                                                anchors {
                                                    fill: parent
                                                    leftMargin: 8
                                                    rightMargin: 8
                                                }
                                                spacing: 6

                                                Text {
                                                    text: isItemActive ? "\uf00c" : "\uf111"
                                                    color: isItemActive ? Theme.colors.bright_green : Theme.colors.bright_foreground
                                                    font.pixelSize: Theme.fontSize
                                                    font.family: Theme.iconFontFamily
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: (modelData && (modelData.label || modelData.name)) ? String(modelData.label || modelData.name) : "Unknown output"
                                                    color: Theme.colors.bright_foreground
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSize
                                                    font.bold: isItemActive
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            MouseArea {
                                                id: sinkOptMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                enabled: !audioService.busy
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    audioWidget.sinkDropdownOpen = false;
                                                    if (modelData && modelData.name) {
                                                        audioService.selectSink(modelData.name);
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Qt.alpha(Theme.colors.bright_foreground, 0.18)
                }

                // --- Input audio (microphone) ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: audioService.inputMuted ? "\uf131" : "\uf130"
                            color: audioService.inputMuted ? Theme.colors.red : Theme.colors.bright_foreground
                            font.pixelSize: Theme.fontSize
                            font.family: Theme.iconFontFamily
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Input"
                            color: Theme.colors.bright_foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                        }

                        Text {
                            text: audioService.inputMuted ? "Muted" : `${audioService.inputVolume}%`
                            color: audioService.inputMuted ? Theme.colors.red : Theme.colors.bright_foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.features: ({
                                    "tnum": 1
                                })
                        }

                        Rectangle {
                            width: 26
                            height: 22
                            radius: 6
                            color: audioService.inputMuted ? Qt.alpha(Theme.colors.red, 0.25) : Qt.alpha(Theme.colors.lighter_background, 0.7)

                            Text {
                                anchors.centerIn: parent
                                text: audioService.inputMuted ? "\uf131" : "\uf130"
                                color: audioService.inputMuted ? Theme.colors.red : Theme.colors.bright_foreground
                                font.pixelSize: Theme.fontSize
                                font.family: Theme.iconFontFamily
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: audioService.toggleInputMute()
                            }
                        }
                    }

                    Item {
                        id: inSliderTrack
                        Layout.fillWidth: true
                        height: 22

                        readonly property real ratio: Math.max(0, Math.min(1, audioService.inputVolume / 100))

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 6
                            radius: 3
                            color: Qt.alpha(Theme.colors.bright_foreground, 0.2)
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width * inSliderTrack.ratio
                            height: 6
                            radius: 3
                            color: audioService.inputMuted ? Theme.colors.red : Theme.colors.accent
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            x: Math.max(0, Math.min(parent.width - width, (parent.width * inSliderTrack.ratio) - (width / 2)))
                            color: Theme.colors.bright_foreground
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onPressed: function (mouse) {
                                const pct = Math.round((mouse.x / width) * 100);
                                audioService.setInputVolume(pct);
                            }
                            onPositionChanged: function (mouse) {
                                if (pressed) {
                                    const pct = Math.round((mouse.x / width) * 100);
                                    audioService.setInputVolume(pct);
                                }
                            }
                        }
                    }

                    // Input device dropdown (max 3 rows + scroll)
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        visible: audioService.sources && audioService.sources.length > 0

                        Rectangle {
                            Layout.fillWidth: true
                            height: 30
                            radius: 8
                            color: sourceTriggerMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.85) : Qt.alpha(Theme.colors.lighter_background, 0.55)
                            border.width: 1
                            border.color: audioWidget.sourceDropdownOpen ? Theme.colors.accent : Qt.alpha(Theme.colors.bright_foreground, 0.2)

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 10
                                    rightMargin: 10
                                }
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    text: audioWidget._activeLabel(audioService.sources, audioService.defaultSource)
                                    color: Theme.colors.bright_foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: audioWidget.sourceDropdownOpen ? "\uf077" : "\uf078"
                                    color: Theme.colors.bright_foreground
                                    font.pixelSize: Theme.fontSize
                                    font.family: Theme.iconFontFamily
                                }
                            }

                            MouseArea {
                                id: sourceTriggerMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    audioWidget.sourceDropdownOpen = !audioWidget.sourceDropdownOpen;
                                    if (audioWidget.sourceDropdownOpen)
                                        audioWidget.sinkDropdownOpen = false;
                                }
                            }
                        }

                        Rectangle {
                            visible: audioWidget.sourceDropdownOpen
                            Layout.fillWidth: true
                            implicitHeight: sourceFlick.height + 8
                            radius: 8
                            color: Qt.alpha(Theme.colors.background, 0.98)
                            border.width: 1
                            border.color: Qt.alpha(Theme.colors.bright_foreground, 0.25)

                            Flickable {
                                id: sourceFlick
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    top: parent.top
                                    margins: 4
                                }
                                height: audioWidget._dropdownHeight(audioService.sources)
                                contentHeight: sourceListCol.implicitHeight
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds

                                ColumnLayout {
                                    id: sourceListCol
                                    width: parent.width
                                    spacing: 2

                                    Repeater {
                                        model: audioService.sources

                                        delegate: Rectangle {
                                            required property var modelData
                                            readonly property bool isItemActive: Boolean(modelData && modelData.active)
                                            Layout.fillWidth: true
                                            height: 28
                                            radius: 6
                                            color: isItemActive ? Qt.alpha(Theme.colors.accent, 0.2) : (sourceOptMouse.containsMouse ? Qt.alpha(Theme.colors.lighter_background, 0.65) : "transparent")

                                            RowLayout {
                                                anchors {
                                                    fill: parent
                                                    leftMargin: 8
                                                    rightMargin: 8
                                                }
                                                spacing: 6

                                                Text {
                                                    text: isItemActive ? "\uf00c" : "\uf111"
                                                    color: isItemActive ? Theme.colors.bright_green : Theme.colors.bright_foreground
                                                    font.pixelSize: Theme.fontSize
                                                    font.family: Theme.iconFontFamily
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: (modelData && (modelData.label || modelData.name)) ? String(modelData.label || modelData.name) : "Unknown input"
                                                    color: Theme.colors.bright_foreground
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSize
                                                    font.bold: isItemActive
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            MouseArea {
                                                id: sourceOptMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                enabled: !audioService.busy
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    audioWidget.sourceDropdownOpen = false;
                                                    if (modelData && modelData.name) {
                                                        audioService.selectSource(modelData.name);
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Text {
                    visible: audioService.lastError !== ""
                    Layout.fillWidth: true
                    text: audioService.lastError
                    color: Theme.colors.red
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    wrapMode: Text.Wrap
                }
            }
        }
    }
}
