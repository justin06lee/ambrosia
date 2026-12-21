import QtQuick
import QtQuick.Effects
import Ambrosia

// Freeform media insert progress sheet, pixel-matched to macOS 27.3
// Freeform.app's CRLInsertProgressPanel.nib (325×128 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 325
    implicitHeight: 128

    property string headingText: "DO NOT LOCALIZE"
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color progRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color progTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color progFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : "#aaaaaa"

    function open(title, cb) { headingText = title || "Inserting…"; progress = 0.0; onCancel = cb || null; visible = true; }
    function dismiss() { const cb = onCancel; visible = false; onCancel = null; if (cb) cb(); }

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
        width: 325
        height: 128
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt title (20, 20, 285×16)
        Text {
            x: 20; y: 20; width: 285; height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Progress bar (20, 50, 285×8, r=4, nested 0.5pt rim)
        Rectangle {
            x: 20; y: 50; width: 285; height: 8; radius: 4
            color: sheet.progRim
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 3.5
                color: sheet.progTrack
            }
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round(285 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8; radius: 4
                color: sheet.progFill
            }
        }

        // Cancel button (239, 84, 66×24, r=7)
        Rectangle {
            x: 239; y: 84; width: 66; height: 24; radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
    }

    Keys.onEscapePressed: dismiss()
}
