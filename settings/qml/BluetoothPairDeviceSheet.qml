import QtQuick
import Ambrosia

// Pair with a Bluetooth Device sheet, pixel-matched to macOS 26
// IOBluetoothUI.framework PairingPanel.nib (525×282 pt).
Rectangle {
    id: root

    implicitWidth: 525
    implicitHeight: 282
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool canPair: false

    signal doneClicked()
    signal pairClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#5f5f5f" : "#a3a3a3"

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
                var ctx = getContext("2d"); ctx.reset()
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
