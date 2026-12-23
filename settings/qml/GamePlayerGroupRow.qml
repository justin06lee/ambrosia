import QtQuick
import Ambrosia

// Multiplayer picker group row with chat badge and disclosure chevron (macOS 27.3 GKDashboardPickerPlayerGroupCell_OSX, 400x62).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string groupTitle: "Game Group"
    property string memberSummary: "3 players"

    signal clicked()

    implicitWidth: 400
    implicitHeight: 62
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: root.dark ? "#b5b5b5" : "#616161"
    readonly property color chevronInk: root.dark ? "#9e9e9e" : "#787878"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia mini green chat-group badge (x=50, y=40, w=12, h=12)
    Canvas {
        x: 50
        y: 40
        width: 12
        height: 12
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var grad = ctx.createLinearGradient(0, 0, 0, 12)
            grad.addColorStop(0.0, "#5be86b")
            grad.addColorStop(1.0, "#1fb839")
            ctx.beginPath()
            ctx.roundedRect(0.25, 0.25, 11.5, 11.5, 3, 3)
            ctx.fillStyle = grad
            ctx.fill()

            // Crisp white speech bubble
            ctx.beginPath()
            ctx.ellipse(2.2, 2.6, 7.6, 5.8)
            ctx.fillStyle = "#ffffff"
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(4.0, 7.6)
            ctx.lineTo(2.8, 9.6)
            ctx.lineTo(5.6, 8.2)
            ctx.closePath()
            ctx.fill()
        }
    }

    // Group title & subtitle
    Text {
        x: 78
        y: 11
        width: 270
        height: 20.5
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Do not localize" : root.groupTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 17
    }

    Text {
        x: 78
        y: 34.5
        width: 270
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Do not localize" : root.memberSummary
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Down disclosure chevron (x=362, y=25.5, w=18, h=11)
    Canvas {
        x: 362
        y: 25.5
        width: 18
        height: 11
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.chevronInk
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(2.5, 2.2)
            ctx.lineTo(9.0, 8.7)
            ctx.lineTo(15.5, 2.2)
            ctx.stroke()
        }
    }

    // Bottom inset separator (x=20, y=60.5, w=360, h=1)
    Rectangle {
        x: 20
        y: 60.5
        width: 360
        height: 1
        color: root.sepColor
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
