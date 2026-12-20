import QtQuick
import QtQuick.Effects
import Ambrosia

// Export Slideshow progress sheet, pixel-matched to macOS 27.3 Photos'
// IPXSlideshowExportViewController.nib (454×98 pt modal sheet).
Item {
    id: sheet

    implicitWidth: 454
    implicitHeight: 98
    property var window: null
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card

    property string statusText: "Exporting Slideshow…"
    property string previewSource: ""
    property real progress: 0
    property bool running: false
    property var onCancelled: null
    property var onFinished: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color trackFill: Theme.dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: Theme.dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: progress > 0 && activeControls ? "#017aff" : "#aaaaaa"
    readonly property color titleInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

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
        visible: !sheet.matchNib
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 454
        height: 98
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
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
