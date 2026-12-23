import QtQuick
import Ambrosia

// Print Dialog Watermark editor pane (PMWatermark, 478x104).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PMWatermark.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 478
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"
    clip: true

    property bool dark: Theme.dark
    property bool controlsEnabled: false
    property string watermarkText: ""
    property int alignmentIndex: 0 // 0=left, 1=center, 2=right, 3=justify
    property int placementIndex: 0 // 0=top, 1=bottom, 2=left, 3=right, 4=diagonal

    signal fontClicked()

    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisText: dark ? "#767575" : "#b8b8b8"
    readonly property color segFill: dark ? "#353333" : "#ebebeb"
    readonly property color segSelFill: dark ? "#424040" : "#dcdcdc"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color iconMuted: dark ? "#848383" : "#b4b4b4"
    readonly property color iconUnsel: dark ? "#7a7979" : "#bdbdbd"
    readonly property color fieldText: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        x: 11; y: -1; width: 456; height: 66; radius: 7
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        TextEdit {
            x: 6; y: 6; width: parent.width - 12; height: parent.height - 12
            text: root.watermarkText
            enabled: root.controlsEnabled
            onTextChanged: root.watermarkText = text
            font.family: Theme.uiFont; font.pixelSize: 28; color: root.fieldText
            clip: true
        }
    }

    Rectangle {
        x: 12; y: 72; width: 42; height: 24; radius: 6
        color: root.controlsEnabled ? root.segFill : root.btnDisFill
        Text {
            anchors.centerIn: parent
            text: "Aa"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.controlsEnabled ? (root.dark ? "#dfdfdf" : "#2b2b2b") : root.btnDisText
        }
        MouseArea {
            anchors.fill: parent; enabled: root.controlsEnabled
            onClicked: root.fontClicked()
        }
    }

    // 4-way text alignment segmented control (62, 72, 104x24)
    Rectangle {
        id: alignSeg
        x: 62; y: 72; width: 104; height: 24; radius: 6
        color: root.segFill

        Rectangle {
            x: root.alignmentIndex * 26; y: 0; width: 26; height: 24; radius: 6
            color: root.segSelFill
        }

        Repeater {
            model: 3
            Rectangle {
                visible: root.alignmentIndex !== index && root.alignmentIndex !== index + 1
                x: (index + 1) * 26; y: 5; width: 1; height: 14
                color: root.segDiv
            }
        }

        Canvas {
            id: alignCanvas
            anchors.fill: parent
            property bool darkMode: root.dark
            property int sel: root.alignmentIndex
            onDarkModeChanged: requestPaint()
            onSelChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                var widths = [
                    [11, 7, 11, 8],
                    [11, 7, 11, 8],
                    [11, 7, 11, 8],
                    [11, 11, 11, 11]
                ];
                for (var s = 0; s < 4; s++) {
                    ctx.fillStyle = (s === root.alignmentIndex) ? root.iconMuted.toString() : root.iconUnsel.toString();
                    var bx = s * 26 + 7.5;
                    for (var r = 0; r < 4; r++) {
                        var lw = widths[s][r];
                        var lx = bx;
                        if (s === 1) lx = bx + (11 - lw) / 2;
                        else if (s === 2) lx = bx + (11 - lw);
                        ctx.fillRect(lx, 7 + r * 3, lw, 1);
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent; enabled: root.controlsEnabled
            onClicked: function(m) {
                var i = Math.floor(m.x / 26);
                if (i >= 0 && i < 4) root.alignmentIndex = i;
            }
        }
    }

    // 5-way watermark placement segmented control (314, 72, 152x24)
    Rectangle {
        id: posSeg
        x: 314; y: 72; width: 152; height: 24; radius: 6
        color: root.segFill

        readonly property var edges: [0, 34, 62, 90, 118, 152]

        Rectangle {
            x: posSeg.edges[root.placementIndex]
            y: 0
            width: posSeg.edges[root.placementIndex + 1] - posSeg.edges[root.placementIndex]
            height: 24; radius: 6
            color: root.segSelFill
        }

        Repeater {
            model: 4
            Rectangle {
                visible: root.placementIndex !== index && root.placementIndex !== index + 1
                x: posSeg.edges[index + 1]; y: 5.5; width: 1; height: 13
                color: root.segDiv
            }
        }

        Canvas {
            id: posCanvas
            anchors.fill: parent
            property bool darkMode: root.dark
            property int sel: root.placementIndex
            onDarkModeChanged: requestPaint()
            onSelChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                var edges = [0, 34, 62, 90, 118, 152];
                for (var s = 0; s < 5; s++) {
                    var cx = (edges[s] + edges[s + 1]) / 2;
                    var col = (s === root.placementIndex) ? root.iconMuted.toString() : root.iconUnsel.toString();
                    ctx.strokeStyle = col;
                    ctx.fillStyle = col;
                    ctx.lineWidth = 1;
                    var px = Math.round(cx - 5) + 0.5;
                    var py = 6.5;
                    ctx.strokeRect(px, py, 10, 11);
                    if (s === 0) {
                        ctx.fillRect(px + 2, py + 2, 6, 1);
                    } else if (s === 1) {
                        ctx.fillRect(px + 2, py + 8, 6, 1);
                    } else if (s === 2) {
                        ctx.fillRect(px + 2, py + 2.5, 1, 6);
                    } else if (s === 3) {
                        ctx.fillRect(px + 7, py + 2.5, 1, 6);
                    } else {
                        ctx.beginPath();
                        ctx.moveTo(px + 2.5, py + 8.5);
                        ctx.lineTo(px + 7.5, py + 3.5);
                        ctx.stroke();
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent; enabled: root.controlsEnabled
            onClicked: function(m) {
                for (var i = 0; i < 5; i++) {
                    if (m.x >= posSeg.edges[i] && m.x < posSeg.edges[i + 1]) {
                        root.placementIndex = i;
                        break;
                    }
                }
            }
        }
    }
}
