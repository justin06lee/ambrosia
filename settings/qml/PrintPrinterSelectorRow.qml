// PrintPrinterSelectorRow — macOS 26 PMPrinterSelection-view-488x30
// Print dialog printer selection row with left label and right-aligned popup control.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 488
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property var printers: ["", "AirPrint Laser", "Office Color", "Save as PDF"]
    property int currentIndex: 0
    signal printerChanged(int index, string name)

    onIsDarkChanged: prnChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12; y: 7.5
        text: "Printer"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Rectangle {
        x: 418.5; y: 3; width: 57.5; height: 24; radius: 6
        color: popArea.pressed
            ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
            : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.printers[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }

        Canvas {
            id: prnChev
            x: parent.width - 17; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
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
