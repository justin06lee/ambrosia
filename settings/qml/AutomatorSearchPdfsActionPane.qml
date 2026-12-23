import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string searchFolder: ""

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    width: 563
    height: 33
    implicitWidth: 563
    implicitHeight: 33

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 10
        y: 11
        text: "Search"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    Rectangle {
        x: 58.5
        y: 8
        width: 260
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.searchFolder
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlInk
        }
        Canvas {
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.3, 5.4); ctx.lineTo(6.0, 2.7); ctx.lineTo(8.7, 5.4)
                ctx.moveTo(3.3, 8.6); ctx.lineTo(6.0, 11.3); ctx.lineTo(8.7, 8.6)
                ctx.stroke()
            }
        }
        MouseArea { id: popMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }

    Text {
        x: 326.5
        y: 11
        text: "for files where:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }
}
