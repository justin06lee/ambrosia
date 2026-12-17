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
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disabledFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disabledInk: Theme.dark ? "#767676" : "#9c9c9c"

    // Bluetooth squircle icon
    Rectangle {
        x: 26; y: 21; width: 52; height: 52; radius: 12
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#159bff" }
            GradientStop { position: 1.0; color: "#0066ff" }
        }
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 3.0; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(18, 17); ctx.lineTo(35, 34); ctx.lineTo(26, 42); ctx.lineTo(26, 10); ctx.lineTo(35, 18); ctx.lineTo(18, 35)
                ctx.stroke()
            }
        }
    }

    Text { x: 94; y: 15; width: 411; height: 16; text: "Pair with a Bluetooth Device"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 95; y: 39; width: 410; height: 40
        text: "Select a Bluetooth device from the list of devices. If your device is not found make sure it is \"discoverable\""
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap
    }

    Text { x: 20; y: 97; width: 112; height: 16; text: "Bluetooth Devices"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 349; y: 239; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Done"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }

    Rectangle {
        x: 433; y: 239; width: 72; height: 24; radius: 6; color: root.canPair ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Pair"; color: root.canPair ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canPair; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.pairClicked() }
    }
}
