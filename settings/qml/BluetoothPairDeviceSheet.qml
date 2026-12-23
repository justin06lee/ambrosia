import QtQuick
import Ambrosia

// Pair with a Bluetooth Device sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PairingPanel.nib (525×282 pt).
Rectangle {
    id: root

    implicitWidth: 525
    implicitHeight: 282
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool canPair: false

    signal doneClicked()
    signal pairClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#5a5959" : "#bdbdbd"

    // Hand-drawn Bluetooth squircle badge (25,21 54×54)
    Rectangle {
        x: 25; y: 21; width: 54; height: 54; radius: 12
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0cb3fa" }
            GradientStop { position: 1.0; color: "#0276fc" }
        }
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 2.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(18, 19); ctx.lineTo(35, 34); ctx.lineTo(26.5, 42); ctx.lineTo(26.5, 12); ctx.lineTo(35, 20); ctx.lineTo(18, 35)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 92; y: 15; width: 415; height: 16
        text: "Pair with a Bluetooth Device"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 93; y: 39; width: 414; height: 40
        text: "Select a Bluetooth device from the list of devices. If your device is not found make sure it is \"discoverable\""
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text {
        x: 18; y: 97; width: 114.5; height: 16
        text: "Bluetooth Devices"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Device list host (20,116 485×103)
    Item { x: 20; y: 116; width: 485; height: 103 }

    Rectangle {
        x: 349; y: 239; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
    Rectangle {
        x: 433; y: 239; width: 72; height: 24; radius: 6
        color: root.canPair ? root.btnFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "Pair"
            color: root.canPair ? root.btnInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        MouseArea { enabled: root.canPair; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pairClicked() }
    }
}
