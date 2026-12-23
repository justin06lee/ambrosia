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

    property var devices: []
    property int selectedIndex: -1
    property string statusText: ""
    property bool canSelect: selectedIndex >= 0 && selectedIndex < devices.length

    signal cancelClicked()
    signal selectClicked(int index)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disabledInk: dark ? "#5a5959" : "#bdbdbd"

    // Bluetooth squircle icon (64×64 frame at 20,15; inner glyph 52×52 at 26,21)
    Rectangle {
        x: 26; y: 21; width: 52; height: 52; radius: 12
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#159bff" }
            GradientStop { position: 1.0; color: "#0066ff" }
        }
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 3.0; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(18, 17); ctx.lineTo(35, 34); ctx.lineTo(26, 42); ctx.lineTo(26, 10); ctx.lineTo(35, 18); ctx.lineTo(18, 35)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 93; y: 15; width: 398; height: 17
        text: "Select Bluetooth Device"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 94; y: 40; width: 470; height: 39
        text: "Select a Bluetooth device from the list of devices. If your device is not found make sure it is \"discoverable\""
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    // Device list container (20,87 544×263)
    Item {
        x: 20; y: 87; width: 544; height: 263
        clip: true
        ListView {
            anchors.fill: parent
            model: root.devices
            visible: root.devices.length > 0
            delegate: Rectangle {
                width: ListView.view.width; height: 24; radius: 4
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : root.labelInk
                    font.family: Theme.uiFont; font.pixelSize: 12
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    Text {
        x: 19; y: 356; width: 546; height: 29
        text: root.statusText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 408; y: 393; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 492; y: 393; width: 72; height: 24; radius: 6; color: root.canSelect ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Select"; color: root.canSelect ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canSelect; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.selectClicked(root.selectedIndex) }
    }
}
