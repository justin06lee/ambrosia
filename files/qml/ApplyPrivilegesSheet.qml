import QtQuick
import QtQuick.Effects
import Ambrosia

// Apply Privileges to Enclosed Items progress sheet, pixel-matched to
// macOS 27.3 Finder's InfoWindowApplyToWindow.nib (424×60 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string folderName: "^0"
    property real progress: 0.0

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: activeControls ? "#007aff" : "#aaaaaa"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    function open(name) {
        folderName = name || qsTr("Folder");
        progress = 0.0;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 424
        height: 60
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Hand-drawn 32×32 metallic gear badge at (11, 14)
        Canvas {
            anchors.left: parent.left; anchors.leftMargin: 11; y: 14; width: 32; height: 32
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.reset()
                var cx = 16, cy = 16, n = 12
                var g = c.createLinearGradient(0, 2, 0, 30)
                g.addColorStop(0, "#d4d4d4"); g.addColorStop(1, "#8d8d8d")
                c.fillStyle = g
                c.beginPath()
                for (var i = 0; i < n; i++) {
                    var a0 = (i * 2 * Math.PI) / n
                    var step = (2 * Math.PI) / n
                    var a1 = a0 + step * 0.14
                    var a2 = a0 + step * 0.38
                    var a3 = a0 + step * 0.52
                    var a4 = a0 + step * 0.86
                    var rIn = 11.8, rOut = 15.6
                    if (i === 0) c.moveTo(cx + rIn * Math.cos(a0), cy + rIn * Math.sin(a0))
                    else c.lineTo(cx + rIn * Math.cos(a0), cy + rIn * Math.sin(a0))
                    c.lineTo(cx + rOut * Math.cos(a1), cy + rOut * Math.sin(a1))
                    c.lineTo(cx + rOut * Math.cos(a2), cy + rOut * Math.sin(a2))
                    c.lineTo(cx + rIn * Math.cos(a3), cy + rIn * Math.sin(a3))
                    c.lineTo(cx + rIn * Math.cos(a4), cy + rIn * Math.sin(a4))
                }
                c.closePath(); c.fill()
                c.globalCompositeOperation = "destination-out"
                c.beginPath(); c.arc(cx, cy, 6.2, 0, Math.PI * 2); c.fill()
                c.globalCompositeOperation = "source-over"
                c.strokeStyle = "#777777"; c.lineWidth = 0.8
                c.beginPath(); c.arc(cx, cy, 8.6, 0, Math.PI * 2); c.stroke()
            }
        }

        // 11pt status text (NSTextField x=55 + 2pt = 57, y=6, w=348, h=14)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 57; y: 6; width: 348; height: 14
            text: qsTr("Applying privileges to “%1”").arg(sheet.folderName)
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Tahoe small 6pt progress bar (x=57, y=33, w=348, h=6, radius=3, nested 0.5pt rim)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 57; y: 33; width: 348; height: 6; radius: 3
            color: sheet.trackRim
            clip: true
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5
                radius: 2.5; color: sheet.trackFill
            }
            Item {
                anchors.left: parent.left; y: 0
                width: Math.max(3, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress))))
                height: parent.height
                clip: true
                Rectangle {
                    width: Math.max(parent.height, parent.width)
                    height: parent.height
                    radius: 3
                    color: sheet.barFill
                }
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
