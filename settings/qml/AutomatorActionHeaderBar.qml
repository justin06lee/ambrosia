import QtQuick
import Ambrosia

// macOS 27 Automator Action Header Bar — pixel-matched to AMActionView-view-414x72 (414x72pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool expanded: true
    property bool resultsActive: true
    property bool optionsEnabled: false
    signal toggleExpanded()
    signal toggleResults()
    signal toggleOptions()
    signal closeAction()

    width: 414
    height: 72
    implicitWidth: 414
    implicitHeight: 72
    color: dark ? "#242222" : "#ffffff"

    Canvas {
        id: chevronCanvas
        x: 14
        y: 20.5
        width: 11
        height: 8
        property bool isDark: root.dark
        property bool isExpanded: root.expanded
        onIsDarkChanged: requestPaint()
        onIsExpandedChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = isDark ? "#808080" : "#bfbfbf"
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (isExpanded) {
                ctx.moveTo(1.5, 1.5)
                ctx.lineTo(5.2, 5.5)
                ctx.lineTo(9.0, 1.5)
            } else {
                ctx.moveTo(3.5, 1.0)
                ctx.lineTo(7.5, 4.0)
                ctx.lineTo(3.5, 7.0)
            }
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.expanded = !root.expanded
                root.toggleExpanded()
            }
        }
    }

    Canvas {
        id: closeCanvas
        x: 388.5
        y: 19.5
        width: 9
        height: 9
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = isDark ? "#9a9a9a" : "#7b7b7b"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(1.5, 1.5)
            ctx.lineTo(7.5, 7.5)
            ctx.moveTo(7.5, 1.5)
            ctx.lineTo(1.5, 7.5)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closeAction()
        }
    }

    Text {
        x: 42
        y: 41.5
        text: "Results"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#9a9a9a" : "#7b7b7b"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleResults()
        }
    }

    Text {
        x: 105.5
        y: 41.5
        text: "Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#565656" : "#b6b6b6"

        MouseArea {
            anchors.fill: parent
            cursorShape: root.optionsEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (root.optionsEnabled) root.toggleOptions()
        }
    }
}
