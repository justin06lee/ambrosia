import QtQuick
import Ambrosia

// Challenge player picker selectable row (macOS 27.3 GKDashboardChallengePlayerPickerCell_OSX, 320x55).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool checked: false
    property string playerName: "Player Name"
    property string statusText: "Available"

    implicitWidth: 320
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color checkOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnBg: root.dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkInk: root.dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: root.dark ? "#b5b5b5" : "#616161"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Checkbox (x=19, y=19.5, w=16, h=16, r=4.5)
    Rectangle {
        x: 19
        y: 19.5
        width: 16
        height: 16
        radius: 4.5
        color: root.checked ? root.checkOnBg : root.checkOffBg

        Canvas {
            anchors.fill: parent
            visible: root.checked
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.checkInk
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.0)
                ctx.lineTo(12.2, 5.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.checked = !root.checked
        }
    }

    // Player name & status
    Text {
        x: 102
        y: 13
        width: 200
        height: 15
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Name Label" : root.playerName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
    }

    Text {
        x: 102
        y: 28
        width: 200
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Status Label" : root.statusText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
