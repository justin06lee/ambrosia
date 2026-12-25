// macOS 27 Automator Filter Items pane — pixel-matched to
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

    property bool dark: Theme.dark
    property bool dk: dark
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
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 12.5
        text: root.filterLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Filter popup button
    Rectangle {
        id: filterPop
        x: 56.5
        y: 9
        width: 160
        height: 20
        radius: 5
        color: filterMa.pressed
            ? (root.dk ? "#484747" : "#dfdfdf")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFilter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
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
        y: 35.5
        text: root.whoseLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    // Whose criteria container NSBox (56.5, 35, 528.5x40, r=10)
    Rectangle {
        x: 56.5
        y: 35
        width: 528.5
        height: 40
        radius: 10
        color: root.dk ? "#2b2929" : "#f7f7f7"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedWhose
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.whoseEnabled
                ? (root.dk ? "#fafafa" : "#060606")
                : (root.dk ? "#6f6e6e" : "#a8a8a8")
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: whoseMa
            anchors.fill: parent
            enabled: root.whoseEnabled
            onClicked: root.whoseClicked()
        }
    }
}
