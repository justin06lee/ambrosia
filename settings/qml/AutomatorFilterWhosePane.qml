// macOS 26 Automator Filter Items pane — pixel-matched to
// FilterItems main-view-595x85 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 595
    implicitHeight: 85
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string filterLabel: "Filter:"
    property string whoseLabel: "Whose:"
    property string selectedFilter: ""
    property string selectedWhose: ""
    property bool whoseEnabled: false

    signal filterClicked()
    signal whoseClicked()

    onDkChanged: {
        chevCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 34.5
        text: root.filterLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Filter popup button
    Rectangle {
        id: filterPop
        x: 56.5
        y: 31
        width: 160
        height: 20
        radius: 5
        color: filterMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFilter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dedede" : "#222222"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2)
                ctx.lineTo(6, 2.2)
                ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8)
                ctx.lineTo(6, 11.8)
                ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: filterMa
            anchors.fill: parent
            onClicked: root.filterClicked()
        }
    }

    Text {
        x: 10
        y: 58.5
        text: root.whoseLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Whose popup pill (disabled by default)
    Rectangle {
        x: 56.5
        y: 57
        width: 171
        height: 18
        radius: 9
        color: root.whoseEnabled
            ? (whoseMa.pressed ? (root.dk ? "#3c3c3c" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3"))
            : (root.dk ? "#252525" : "#eeeeee")

        Text {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedWhose
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.whoseEnabled
                ? (root.dk ? "#fafafa" : "#060606")
                : (root.dk ? "#606060" : "#a8a8a8")
            renderType: Text.QtRendering
        }

        MouseArea {
            id: whoseMa
            anchors.fill: parent
            enabled: root.whoseEnabled
            onClicked: root.whoseClicked()
        }
    }
}
