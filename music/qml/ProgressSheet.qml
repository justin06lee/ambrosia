import QtQuick
import QtQuick.Effects
import Ambrosia

// Music operation progress sheet, pixel-matched to macOS 26 Music's
// ProgressDialog.nib (340×99 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string heading: ""
    property string timeRemaining: ""
    property real progress: 0.0
    property var onStop: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color subInk: Theme.dark ? "#a4a4a4" : "#808080"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(title, cb) {
        heading = title || "";
        timeRemaining = "";
        progress = 0.0;
        onStop = cb || null;
        visible = true;
    }

    function dismiss() {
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
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 340
        height: 99
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Top heading (20, 8, 300×16)
        Text {
            x: 20
            y: 8
            width: 300
            height: 16
            text: sheet.heading
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Small progress bar (20, 38, 220×6, r=3, 0.5pt rim)
        Rectangle {
            x: 20
            y: 38
            width: 220
            height: 6
            radius: 3
            color: Theme.dark ? "#303030" : "#dedede"
            border.width: 0.5
            border.color: Theme.dark ? "#383838" : "#cecece"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3, Math.round(220 * Math.max(0, Math.min(1, sheet.progress))))
                height: 6
                radius: 3
                color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Stop button (250, 29, 70×24, r=6)
        Rectangle {
            x: 250
            y: 29
            width: 70
            height: 24
            radius: 6
            color: stopArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Stop"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: stopArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Time remaining label (20, 63, 300×16)
        Text {
            x: 20
            y: 63
            width: 300
            height: 16
            text: sheet.timeRemaining !== "" ? sheet.timeRemaining : "time remaining"
            color: sheet.timeRemaining !== "" ? sheet.labelInk : sheet.subInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    Keys.onEscapePressed: dismiss()
}
