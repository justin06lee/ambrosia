import QtQuick
import QtQuick.Effects
import Ambrosia

// Export Slideshow progress sheet, pixel-matched to macOS 27.3 Photos'
// IPXSlideshowExportViewController.nib (454×98 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 454
    implicitHeight: 98
    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card

    property string statusText: qsTr("Exporting Slideshow…")
    property string previewSource: ""
    property real progress: 0
    property bool running: false
    property bool liveJob: false
    property var onCancelled: null
    property var onFinished: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#464545" : "#dfdfdf"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: progress > 0 && activeControls ? "#017aff" : "#aaaaaa"
    readonly property color titleInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function start(thumbSrc, title, onDone, onAbort, isLive) {
        previewSource = thumbSrc || "";
        statusText = title || qsTr("Exporting Slideshow…");
        progress = isLive ? 0.08 : 0;
        liveJob = !!isLive;
        onFinished = onDone || null;
        onCancelled = onAbort || null;
        running = true;
        visible = true;
        stepTimer.restart();
    }

    function finishLive(ok) {
        stepTimer.stop();
        progress = 1;
        running = false;
        liveJob = false;
        const cb = onFinished;
        onFinished = null;
        onCancelled = null;
        visible = false;
        if (cb) cb(ok);
    }

    function cancel() {
        stepTimer.stop();
        running = false;
        liveJob = false;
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
            if (sheet.liveJob) {
                sheet.progress = Math.min(0.92, sheet.progress + (0.92 - sheet.progress) * 0.05);
                return;
            }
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
        color: sheet.dark ? "#40000000" : "#26000000"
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
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Slide thumbnail preview (20, 17, 95×63 pt; blank until set).
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 17
            width: 95
            height: 63
            clip: true

            Image {
                anchors.fill: parent
                visible: sheet.previewSource !== ""
                source: sheet.previewSource
                sourceSize: Qt.size(190, 126)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }
        }

        // Status label ("Exporting Slideshow...", 133, 20, 207×15 pt, 12pt Regular; 2pt NSTextField inset).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 135
            y: 20
            width: 205
            height: 15
            text: sheet.matchNib ? "Exporting Slideshow..." : sheet.statusText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 12 })
            renderType: Text.NativeRendering
            color: sheet.titleInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress indicator (135, 43, 203×8 pt nested 0.5pt rim + track + fill).
        Rectangle {
            id: track
            anchors.left: parent.left
            anchors.leftMargin: 135
            y: 43
            width: 203
            height: 8
            radius: 4
            color: sheet.trackRim
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.trackFill
            }

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: Math.max(4, Math.min(parent.width, Math.round(parent.width * sheet.progress)))
                height: parent.height
                radius: 4
                color: sheet.barFill
            }
        }

        // Cancel button (358, 35, 76×24 pt, radius 7).
        Rectangle {
            id: cancelBtn
            anchors.left: parent.left
            anchors.leftMargin: 358
            y: 35
            width: 76
            height: 24
            radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: activeFocus ? 2 : 0
            border.color: "#017aff"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.cancel(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.cancel(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.cancel(); }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.cancel()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.cancel(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.cancel()
    }

}
