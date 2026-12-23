import QtQuick
import Ambrosia

// Select Bluetooth Device sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework DeviceSelector.nib (584×430 pt).
Rectangle {
    id: root

    implicitWidth: 584
    implicitHeight: 430
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool canSelect: false

    signal cancelClicked()
    signal selectClicked()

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
        x: 91; y: 15; width: 402; height: 17
        text: "Select Bluetooth Device"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 92; y: 40; width: 474; height: 39
        text: "Select a Bluetooth device from the list of devices. If your device is not found make sure it is \"discoverable\""
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    // Device list host (20,87 544×263)
    Item { x: 20; y: 87; width: 544; height: 263 }

    Rectangle {
        x: 408; y: 393; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 492; y: 393; width: 72; height: 24; radius: 6
        color: root.canSelect ? root.btnFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "Select"
            color: root.canSelect ? root.btnInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        MouseArea { enabled: root.canSelect; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectClicked() }
    }
}
