// PrintPrinterSelectorRow — macOS 27.3 PMPrinterSelection-view-488x30
// Print dialog printer selection row with left label and right-aligned popup control.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 488
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var printers: ["", "AirPrint Laser", "Office Color", "Save as PDF"]
    property int currentIndex: 0
    signal printerChanged(int index, string name)

    onDarkChanged: prnChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12; y: 7.5
        text: "Printer"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 418.5; y: 3; width: 57.5; height: 24; radius: 6
        color: popArea.pressed
            ? (root.dark ? "#4c4b4b" : "#dedede")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.printers[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#262626"
        }

        Canvas {
            id: prnChev
            x: parent.width - 17; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5.5, 1.5); ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5.5, 10.5); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.printers.length
                root.printerChanged(root.currentIndex, root.printers[root.currentIndex])
            }
        }
    }
}
