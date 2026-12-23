import QtQuick
import Ambrosia 1.0

// Expansion Slot Utility PCIe slot card row matched to macOS 27.3
// Expansion Slot Utility.app/ESUSlotViewController.nib (319x82).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string upperSlotIndex: "0"
    property string lowerSlotIndex: "0"
    property string poolLabel: ""

    implicitWidth: 319
    implicitHeight: 82
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardUpperBg: dark ? "#6c6b6b" : "#b2b2b2"
    readonly property color cardLowerBg: dark ? "#9c9b9b" : "#7c7c7c"
    readonly property color slotHousingUpper: dark ? "#909090" : "#8d8d8d"
    readonly property color slotHousingLower: dark ? "#d8d8d8" : "#404040"
    readonly property color slotInner: dark ? "#6c6b6b" : "#a8a8a8"
    readonly property color slotInnerLower: dark ? "#999999" : "#7c7c7c"
    readonly property color indexUpperInk: dark ? "#9c9b9b" : "#808080"
    readonly property color indexLowerInk: dark ? "#fafafa" : "#060606"
    readonly property color dashColor: dark ? "#5b5959" : "#bfbfbf"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Upper expansion card chassis (x=0, y=1, w=194, h=80, r=5)
    Rectangle {
        x: 0
        y: 1
        width: 194
        height: 80
        radius: 5
        color: root.cardUpperBg
    }

    // Lower full-width PCIe slot rail (x=0, y=62, w=194, h=20, r=5)
    Rectangle {
        x: 0
        y: 62
        width: 194
        height: 20
        radius: 5
        color: root.cardLowerBg
    }

    component PcieConnector: Canvas {
        width: 94
        height: 10
        property color housingColor: root.slotHousingUpper
        property color pinBgColor: root.slotInner
        onHousingColorChanged: requestPaint()
        onPinBgColorChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = housingColor
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 2, 2)
            ctx.fill()

            // Main long pin rail + short notched pin bay
            ctx.fillStyle = pinBgColor
            ctx.fillRect(4, 2, 70, 6)
            ctx.fillRect(77, 2, 11, 6)

            // Subtle gold/metallic pin teeth along upper/lower edges
            ctx.fillStyle = housingColor
            for (var px = 6; px < 72; px += 3) {
                ctx.fillRect(px, 2, 1, 1.2)
                ctx.fillRect(px, 6.8, 1, 1.2)
            }
            for (var qx = 79; qx < 87; qx += 3) {
                ctx.fillRect(qx, 2, 1, 1.2)
                ctx.fillRect(qx, 6.8, 1, 1.2)
            }
        }
    }

    // Upper right PCIe connector (x=98, y=21)
    PcieConnector {
        x: 98
        y: 21
        housingColor: root.slotHousingUpper
        pinBgColor: root.slotInner
    }

    // Lower dual PCIe connectors (x=2, y=67 & x=98, y=67)
    PcieConnector {
        x: 2
        y: 67
        housingColor: root.slotHousingLower
        pinBgColor: root.slotInnerLower
    }
    PcieConnector {
        x: 98
        y: 67
        housingColor: root.slotHousingLower
        pinBgColor: root.slotInnerLower
    }

    // Upper slot index
    Text {
        x: 200
        y: 19.5
        width: 14
        height: 13
        text: root.upperSlotIndex
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.indexUpperInk
        verticalAlignment: Text.AlignVCenter
    }

    // Upper lane dashes (at x=256, y=25 and x=279, y=25)
    Rectangle {
        x: 256
        y: 25
        width: 8
        height: 2
        radius: 1
        color: root.dashColor
    }
    Rectangle {
        x: 279
        y: 25
        width: 8
        height: 2
        radius: 1
        color: root.dashColor
    }

    // Lower slot index (bold)
    Text {
        x: 201
        y: 65.5
        width: 14
        height: 13
        text: root.lowerSlotIndex
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Bold
        color: root.indexLowerInk
        verticalAlignment: Text.AlignVCenter
    }
}
