import QtQuick
import QtQuick.Effects
import Ambrosia

// Music operation progress sheet, pixel-matched to macOS 27.3 Music's
// ProgressDialog.nib (340×99 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 340
    implicitHeight: 99

    property string heading: ""
    property string timeRemaining: ""
    property real progress: 0.0
    property var onStop: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color subInk: dark ? "#dadada" : "#515151"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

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
        height: 99
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Top heading (20, 8, 300×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 8
            width: 300
            height: 16
            text: sheet.heading
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Small progress bar (20, 38, 220×6, r=3, nested 0.5pt rim)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 38
            width: 220
            height: 6
            radius: 3
            color: sheet.dark ? "#454444" : "#e5e5e5"
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 2.5
                color: sheet.dark ? "#3b3a3a" : "#f3f3f3"
            }

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: Math.max(3, Math.round(220 * Math.max(0, Math.min(1, sheet.progress))))
                height: 6
                radius: 3
                color: sheet.activeControls ? sheet.accentBlue : (sheet.dark ? "#7a7979" : "#a3a3a3")
            }
        }

        // Stop button (250, 29, 70×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 250
            y: 29
            width: 70
            height: 24
            radius: 7
            color: stopArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Stop")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: stopArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Time remaining label (20, 63.5, 300×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 63.5
            width: 300
            height: 16
            text: sheet.timeRemaining !== "" ? sheet.timeRemaining : qsTr("time remaining")
            color: sheet.timeRemaining !== "" ? sheet.labelInk : sheet.subInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
