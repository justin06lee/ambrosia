import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string destinationFolder: ""
    property bool replaceExisting: false

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    width: 348
    height: 39
    implicitWidth: 348
    implicitHeight: 39

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 8
        y: 13
        width: 20.5
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "To:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    Rectangle {
        x: 34.5
        y: 10
        width: 157
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.destinationFolder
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

    Item {
        x: 199.5
        y: 13
        width: 140
        height: 14
        Rectangle {
            width: 14; height: 14; radius: 3.5
            color: root.replaceExisting ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent
                visible: root.replaceExisting
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19
            y: 0
            text: "Replacing existing files"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.replaceExisting = !root.replaceExisting
        }
    }
}
