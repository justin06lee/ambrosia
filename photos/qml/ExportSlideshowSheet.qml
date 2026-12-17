import QtQuick
import QtQuick.Effects
import Ambrosia
import Photos

// Export Slideshow progress sheet, pixel-matched to macOS 26 Photos'
// IPXSlideshowExportViewController.nib (454×98 pt modal sheet).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property alias cardItem: card

    property string statusText: "Exporting Slideshow…"
    property string previewSource: ""
    property real progress: 0
    property bool running: false
    property var onCancelled: null
    property var onFinished: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color trackFill: Theme.dark ? "#303030" : "#f0f0f0"
    readonly property color trackRim: Theme.dark ? "#383838" : "#dfdfdf"
    readonly property color barFill: activeControls ? "#017aff" : "#aaaaaa"
    readonly property color titleInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function start(thumbSrc, title, onDone, onAbort) {
        previewSource = thumbSrc || "";
        statusText = title || "Exporting Slideshow…";
        progress = 0;
        onFinished = onDone || null;
        onCancelled = onAbort || null;
        running = true;
        visible = true;
        stepTimer.restart();
    }

    function cancel() {
        stepTimer.stop();
        running = false;
        const cb = onCancelled;
        onCancelled = null;
        onFinished = null;
        visible = false;
        if (cb) cb();
    }

    Timer {
        id: stepTimer
        interval: 80
        repeat: true
        onTriggered: {
            sheet.progress = Math.min(1, sheet.progress + 0.04);
            if (sheet.progress >= 1) {
                stepTimer.stop();
                sheet.running = false;
                const cb = sheet.onFinished;
                sheet.onFinished = null;
                sheet.onCancelled = null;
                sheet.visible = false;
                if (cb) cb();
            }
        }
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 454
        height: 98
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Slide thumbnail preview (20, 17, 95×63 pt; blank until set).
        Item {
            x: 20
            y: 17
            width: 95
            height: 63
            clip: true

            Image {
                anchors.fill: parent
                visible: sheet.previewSource !== ""
                source: sheet.previewSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }
        }

        // Status label ("Exporting Slideshow…", 133, 20, 207×15 pt, 12pt Regular; 2pt NSTextField inset).
        Text {
            x: 135
            y: 19
            width: 205
            height: 15
            text: sheet.statusText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Normal
            color: sheet.titleInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress indicator (135, 43, 203×8 pt capsule track + fill).
        Item {
            x: 135
            y: 43
            width: 203
            height: 8

            Rectangle {
                id: track
                anchors.fill: parent
                radius: 4
                color: sheet.trackFill
                border.width: 0.5
                border.color: sheet.trackRim
                clip: true

                Item {
                    x: 0
                    y: 0
                    width: Math.max(4, Math.min(parent.width, Math.round(parent.width * sheet.progress)))
                    height: parent.height
                    clip: true

                    Rectangle {
                        x: 0
                        y: 0
                        width: Math.max(parent.height, parent.width)
                        height: parent.height
                        radius: 4
                        color: sheet.barFill
                    }
                }
            }
        }

        // Cancel button (358, 35, 76×24 pt, macOS 26 Tahoe push-button corner radius 6pt).
        Rectangle {
            id: cancelBtn
            x: 358
            y: 35
            width: 76
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.cancel()
            }
        }
    }

    Keys.onEscapePressed: sheet.cancel()
}
