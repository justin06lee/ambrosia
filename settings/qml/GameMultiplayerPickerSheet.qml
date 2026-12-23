import QtQuick
import Ambrosia

// Multiplayer friend & group invite picker sheet (macOS 27.3 GKDashboardMultiplayerPickerViewController_OSX, 540x620).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string navTitle: "Invite Players"
    property string navSubtitle: "Choose Friends"
    property string headingText: "Choose Players"
    property string descriptionText: "Invite friends to start a multiplayer game"

    signal cancelled()
    signal composeMessage()
    signal sendInvites()

    implicitWidth: 540
    implicitHeight: 620
    width: implicitWidth
    height: implicitHeight

    readonly property color bodyBg: root.dark ? "#242222" : "#ffffff"
    readonly property color headerBg: root.dark ? "#282828" : "#f0f0f0"
    readonly property color sepColor: root.dark ? "#424242" : "#d8d8d8"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color cancelInk: root.dark ? "#e0e0e0" : "#262626"
    readonly property color secondaryInk: root.dark ? "#b5b5b5" : "#616161"
    readonly property color subInk: root.dark ? "#d4d4d4" : "#404040"
    readonly property color iconInk: root.dark ? "#9e9e9e" : "#787878"

    // Main body
    Rectangle {
        anchors.fill: parent
        color: root.bodyBg
    }

    // Header visual effect backdrop (y=0..168)
    Rectangle {
        x: 0
        y: 0
        width: parent.width
        height: 168
        color: root.headerBg
    }

    // Top navigation bar (y=0..56)
    Text {
        x: 20
        y: 17.5
        text: "Cancel"
        color: root.cancelInk
        font.family: Theme.uiFont
        font.pixelSize: 17

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Text {
        x: 201
        y: 10
        width: 120
        height: 20.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Do not localize" : root.navTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 17
    }

    Text {
        x: 201
        y: 30
        width: 120
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Do not localize" : root.navSubtitle
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Compose message icon button (x=445, y=14.5, w=29, h=27)
    Canvas {
        x: 445
        y: 14.5
        width: 29
        height: 27
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.iconInk
            ctx.lineWidth = 1.75
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            // Speech bubble with bottom-left tail
            ctx.beginPath()
            ctx.moveTo(6.5, 4.0)
            ctx.lineTo(22.5, 4.0)
            ctx.quadraticCurveTo(26.0, 4.0, 26.0, 7.5)
            ctx.lineTo(26.0, 17.0)
            ctx.quadraticCurveTo(26.0, 20.5, 22.5, 20.5)
            ctx.lineTo(12.2, 20.5)
            ctx.lineTo(8.0, 24.5)
            ctx.lineTo(8.0, 20.5)
            ctx.lineTo(6.5, 20.5)
            ctx.quadraticCurveTo(3.0, 20.5, 3.0, 17.0)
            ctx.lineTo(3.0, 7.5)
            ctx.quadraticCurveTo(3.0, 4.0, 6.5, 4.0)
            ctx.stroke()
            // Plus sign inside
            ctx.beginPath()
            ctx.moveTo(14.5, 8.5)
            ctx.lineTo(14.5, 16.0)
            ctx.moveTo(10.75, 12.25)
            ctx.lineTo(18.25, 12.25)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.composeMessage()
        }
    }

    // Send invites circular up-arrow icon button (x=494, y=14.5, w=26, h=26)
    Canvas {
        x: 494
        y: 14.5
        width: 26
        height: 26
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.arc(13, 13, 11, 0, Math.PI * 2)
            ctx.fillStyle = root.iconInk
            ctx.fill()

            ctx.strokeStyle = root.headerBg
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(13, 18.0)
            ctx.lineTo(13, 8.2)
            ctx.moveTo(9.0, 12.0)
            ctx.lineTo(13, 8.0)
            ctx.lineTo(17.0, 12.0)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.sendInvites()
        }
    }

    // Large heading & subtitle
    Text {
        x: 20
        y: 59
        width: 500
        height: 31
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Do not localize" : root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 26
    }

    Text {
        x: 20
        y: 96
        width: 500
        height: 20.5
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Do not localize" : root.descriptionText
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 17
    }

    // Bottom header separator (y=166.5, h=1)
    Rectangle {
        x: 0
        y: 166.5
        width: parent.width
        height: 1
        color: root.sepColor
    }
}
