// macOS 27.3 Print Panel Printer Options disclosure row (PMVendorPrinterOptions-view-478x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 24

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string titleText: "Printer Options"
    property bool expanded: false
    signal toggled(bool expanded)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Canvas {
        id: discCanvas
        x: 6
        y: 5
        width: 12
        height: 14
        property bool darkMode: root.dark
        property bool isExpanded: root.expanded
        onDarkModeChanged: requestPaint()
        onIsExpandedChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = darkMode ? "#8e8d8d" : "#b8b8b8"
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (isExpanded) {
                ctx.moveTo(2.0, 5.0)
                ctx.lineTo(5.5, 8.5)
                ctx.lineTo(9.0, 5.0)
            } else {
                ctx.moveTo(3.5, 3.2)
                ctx.lineTo(7.0, 6.7)
                ctx.lineTo(3.5, 10.2)
            }
            ctx.stroke()
        }
    }

    Text {
        x: 20
        y: 4.5
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.expanded = !root.expanded
            root.toggled(root.expanded)
        }
    }
}
