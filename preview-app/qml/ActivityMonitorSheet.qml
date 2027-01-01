import QtQuick
import QtQuick.Effects
import Ambrosia

// Preview activity progress sheet, pixel-matched to macOS 27.3 Preview's
// PVActivityMonitor.nib (434×124 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 434
    implicitHeight: 124

    property string heading: ""
    property string detail: ""
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: dark ? "#067eff" : "#0078f9"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(title, sub, cb) {
        heading = title || "";
        detail = sub || "";
        progress = 0.0;
        onCancel = cb || null;
        visible = true;
    }

    function dismiss() {
        const cb = onCancel;
        visible = false;
        onCancel = null;
        if (cb)
            cb();
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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
        width: 434
        height: 124
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Top bold 11pt status heading (16+2=18, y=20, 305×14)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 20
            width: 305
            height: 14
            text: sheet.heading
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (17, 63, 305×8, r=4, nested 0.5pt rim)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 17
            y: 63
            width: 305
            height: 8
            radius: 4
            color: sheet.dark ? "#454444" : "#e5e5e5"
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.dark ? "#3b3a3a" : "#f3f3f3"
            }

            Item {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(4, Math.round(305 * Math.max(0, Math.min(1, sheet.progress))))
                clip: true
                Rectangle {
                    anchors.left: parent.left
                    width: Math.max(8, parent.width)
                    height: 8
                    radius: 4
                    color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
                }
            }
        }

        // Bottom 11pt detail text (18, 82, 305×22)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 82
            width: 305
            height: 22
            text: sheet.detail
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignTop
            elide: Text.ElideRight
        }

        // Cancel button (330, 53, 84×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 330
            y: 53
            width: 84
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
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
