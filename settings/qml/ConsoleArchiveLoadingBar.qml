// macOS 26 Console Archive Loading bar (ArchiveViewController-view-622x32).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 622
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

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
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            visible: root.selectedFilter.length > 0
            x: 8
            width: parent.width - 22
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFilter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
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
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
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
        color: root.dark ? "#fafafa" : "#060606"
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
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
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
