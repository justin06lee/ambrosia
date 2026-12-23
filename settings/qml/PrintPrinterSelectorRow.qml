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
        color: root.dark ? "#fbfbfb" : "#050505"
    }

    // macOS 27.3 borderless PMPopUpButton (right-aligned value + 20x20 circular chevron badge at 452.5, 5)
    Item {
        x: 200; y: 3; width: 276; height: 24

        Text {
            x: 0; width: 240.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: root.printers[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Rectangle {
            x: 252.5; y: 2; width: 20; height: 20; radius: 10
            color: popArea.pressed
                ? (root.dark ? "#444242" : "#dadada")
                : (root.dark ? "#353333" : "#ebebeb")

            Canvas {
                id: prnChev
                x: 4; y: 4; width: 12; height: 12
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
