import QtQuick
import QtQuick.Effects
import Ambrosia

// Photo Booth avatar/profile picture crop sheet, pixel-matched to macOS 27.3
// Photo Booth.app's ProfileSheet.nib (276×320 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 276
    implicitHeight: 320

    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(cb) { onChoice = cb || null; visible = true; }
    function choose(res) {
        const cb = onChoice; visible = false; onChoice = null;
        if (cb) cb(res);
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
        width: 276
        height: 320
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 250×250 avatar crop preview container (13, 10)
        Item {
            x: 13; y: 10; width: 250; height: 250
        }

        // Cancel button (112, 276, 70×24, r=7)
        Rectangle {
            x: 112; y: 276; width: 70; height: 24; radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.choose("cancel") }
        }

        // Set button (192, 276, 70×24, r=7)
        Rectangle {
            x: 192; y: 276; width: 70; height: 24; radius: 7
            color: setMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: "Set"
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: setMa; anchors.fill: parent; onClicked: sheet.choose("set") }
        }
    }

    Keys.onEscapePressed: choose("cancel")
}
