import QtQuick
import QtQuick.Effects
import Ambrosia

// Bluetooth File Exchange transfer progress sheet, pixel-matched to macOS 27.3
// Bluetooth File Exchange.app's ObjectPushSender.nib (352×138 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 352
    implicitHeight: 138

    property string headingText: "Sending file \"file.foo\" to \"recipient\". - Do not loc\n12345"
    property string transferredText: "2.6 MB of 10 MB - Do not loc"
    property string remainingText: "6 seconds - Do not loc"
    property real progress: 0.0
    property var onStop: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color progRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color progTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color progFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : "#aaaaaa"

    function open(fileName, recipient, cb) {
        headingText = "Sending file \"" + (fileName || "file") + "\" to \"" + (recipient || "device") + "\".";
        transferredText = "0 KB";
        remainingText = "Calculating…";
        progress = 0.0;
        onStop = cb || null;
        visible = true;
    }

    function stopTransfer() {
        const cb = onStop;
        visible = false;
        onStop = null;
        if (cb)
            cb();
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 352
        height: 138
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia Bluetooth badge icon (22, 17, 45×45)
        Canvas {
            x: 22
            y: 17
            width: 45
            height: 45
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                // Blue isometric diamond base
                const g = c.createLinearGradient(0, 20, 0, 44);
                g.addColorStop(0, "#1d8dff");
                g.addColorStop(1, "#0056eb");
                c.fillStyle = g;
                c.beginPath();
                c.moveTo(22.5, 21);
                c.lineTo(43, 32);
                c.lineTo(22.5, 43);
                c.lineTo(2, 32);
                c.closePath();
                c.fill();
                // Crisp white Bluetooth rune
                c.strokeStyle = "#ffffff";
                c.lineWidth = 2.6;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(15, 13);
                c.lineTo(30, 26);
                c.lineTo(22.5, 33.5);
                c.lineTo(22.5, 5.5);
                c.lineTo(30, 13);
                c.lineTo(15, 26);
                c.stroke();
            }
        }

        // Bold 11pt status heading (85, 17, 238×44)
        Text {
            x: 85
            y: 17
            width: 238
            height: 44
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            wrapMode: Text.WordWrap
            lineHeight: 1.04
            renderType: Text.NativeRendering
        }

        // Progress bar (21, 76, 248×6, r=3, nested 0.5pt rim)
        Rectangle {
            x: 21
            y: 76
            width: 248
            height: 6
            radius: 3
            color: sheet.progRim

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 2.5
                color: sheet.progTrack
            }

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3, Math.round(248 * Math.max(0, Math.min(1, sheet.progress))))
                height: 6
                radius: 3
                color: sheet.progFill
            }
        }

        // Small Stop button (277, 68, 57×20, r=5)
        Rectangle {
            x: 277
            y: 68
            width: 57
            height: 20
            radius: 5
            color: stopMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Stop"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
            MouseArea { id: stopMa; anchors.fill: parent; onClicked: sheet.stopTransfer() }
        }

        // Transferred row (y=94)
        Text {
            x: 21
            y: 94
            width: 99
            height: 14
            text: "Transferred:"
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
        Text {
            x: 122
            y: 94
            width: 211
            height: 14
            text: sheet.transferredText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Time remaining row (y=112)
        Text {
            x: 21
            y: 112
            width: 99
            height: 14
            text: "Time remaining:"
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
        Text {
            x: 122
            y: 112
            width: 211
            height: 14
            text: sheet.remainingText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
    }

    Keys.onEscapePressed: stopTransfer()
}
