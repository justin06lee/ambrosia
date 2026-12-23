import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string targetKind: "tracks"
    property var targetChoices: ["tracks", "playlists", "sources"]

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    width: 500
    height: 44
    implicitWidth: 500
    implicitHeight: 44

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 10
        y: 10
        text: "Find"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    Rectangle {
        x: 40.5
        y: 7
        width: 82.5
        height: 20
        radius: 5
        color: kindMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.targetKind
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
        MouseArea {
            id: kindMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.targetChoices.indexOf(root.targetKind)
                root.targetKind = root.targetChoices[(idx + 1) % root.targetChoices.length]
            }
        }
    }

    Text {
        x: 131
        y: 9
        text: "where:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }
}
