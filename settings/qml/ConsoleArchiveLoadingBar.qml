// macOS 27.3 Console Archive Loading bar (ArchiveViewController, 622×32 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 622
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string selectedFilter: ""
    property string loadingText: "Loading archive"
    property bool spinning: false
    property int phase: 0
    signal filterClicked()

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinCanvas.requestPaint()
        }
    }

    Text {
        x: 0
        y: 9.5
        text: "Showing:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    // Small popup pill: x=56..118 (w=62), y=6..26 (h=20), r=5
    Rectangle {
        x: 56
        y: 6
        width: 62
        height: 20
        radius: 5
        color: filtMa.pressed
            ? (root.dark ? "#474646" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            visible: root.selectedFilter.length > 0
            x: 8
            width: parent.width - 22
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFilter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: 45
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.8)
                ctx.lineTo(5.0, 2.2)
                ctx.lineTo(7.8, 4.8)
                ctx.moveTo(2.2, 7.2)
                ctx.lineTo(5.0, 9.8)
                ctx.lineTo(7.8, 7.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: filtMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.filterClicked()
        }
    }

    // Right status text: x=515.5..597.5, y=9.5
    Text {
        x: 515
        y: 9.5
        text: root.loadingText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    // 16x16 8-spoke spinner at x=606..622, y=8..24
    Canvas {
        id: spinCanvas
        x: 606
        y: 8
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = root.dark
                ? ["#6d6c6c", "#2d2c2c", "#373636", "#414040", "#4b4949", "#545454", "#5c5c5c", "#656464"]
                : ["#c5c5c5", "#f9f9f9", "#f1f1f1", "#eaeaea", "#e3e3e3", "#dbdbdb", "#d4d4d4", "#cdcdcd"]
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                var ci = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[ci]
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(ang) * 4.0, 8 + Math.sin(ang) * 4.0)
                ctx.lineTo(8 + Math.cos(ang) * 7.0, 8 + Math.sin(ang) * 7.0)
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinCanvas.requestPaint() }
        }
    }
}
