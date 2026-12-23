// ColorSyncGammaTablePane.qml — ColorSync Video Card Gamma Table (vcgt) tag inspector pane
// Nib: ColorSync Utility.app/VcgtTag-view-508x340 (508x340)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 508
    implicitHeight: 340
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int channelIndex: 0
    property string minValue: ""
    property string maxValue: ""
    property string gammaValue: ""

    readonly property var channels: ["Red", "Green", "Blue"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Channel selector popup
    Item {
        x: 353.5; y: 20; width: 134.5; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.channels[root.channelIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlText
        }
        Canvas {
            id: vcgtChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { vcgtChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.channelIndex = (root.channelIndex + 1) % root.channels.length
        }
    }

    // Channel metrics
    Repeater {
        model: [
            { lbl: "Minimum:", val: root.minValue, y: 63 },
            { lbl: "Maximum:", val: root.maxValue, y: 85 },
            { lbl: "Gamma:", val: root.gammaValue, y: 107 }
        ]
        delegate: Item {
            required property var modelData
            x: 0; y: modelData.y; width: root.width; height: 16
            Text {
                x: 351.5; y: 0; width: 64.5; height: 16
                horizontalAlignment: Text.AlignRight
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText
            }
            Text {
                x: 421; y: 0; width: 69; height: 16
                text: modelData.val
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText
            }
        }
    }
}
