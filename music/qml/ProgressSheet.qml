import QtQuick
import QtQuick.Effects
import Ambrosia

// Music operation progress sheet, pixel-matched to macOS 27.3 Music's
// ProgressDialog.nib (340×116 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 340
    implicitHeight: 116

    property string heading: ""
    property string timeRemaining: ""
    property real progress: 0.0
    property var onStop: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color accentBlue: "#007aff"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color subInk: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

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
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 340
        height: 116
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Top heading (20, 25, 300×16)
        Text {
            x: 20
            y: 25
            width: 300
            height: 16
            text: sheet.heading
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Small progress bar (20, 55, 220×6, r=3, nested 0.5pt rim)
        Rectangle {
            x: 20
            y: 55
            width: 220
            height: 6
            radius: 3
            color: sheet.dark ? "#3d3b3b" : "#dfdfdf"

            Rectangle {
                x: 0.5
                y: 0.5
                width: parent.width - 1
                height: parent.height - 1
                radius: 2.5
                color: sheet.dark ? "#353333" : "#f0f0f0"
            }

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3, Math.round(220 * Math.max(0, Math.min(1, sheet.progress))))
                height: 6
                radius: 3
                color: sheet.activeControls ? sheet.accentBlue : "#ababab"
            }
        }

        // Stop button (250, 46, 70×24, r=6)
        Rectangle {
            x: 250
            y: 46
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

        // Time remaining label (20, 80, 300×16)
        Text {
            x: 20
            y: 80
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
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
