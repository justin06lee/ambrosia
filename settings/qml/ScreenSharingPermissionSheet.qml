import QtQuick
import Ambrosia 1.0

// Screen Sharing invitation permission sheet matched to macOS 27.3
// SSInvitationAgent.app/PermissionWindowController.nib (523x246).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Title"
    property string messageText: "Message"
    property bool allowControl: true

    signal blockUserClicked()
    signal declined()
    signal accepted(bool allowControl)

    implicitWidth: 523
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDotInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 blue screen-sharing invitation emblem
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            var r = 12, x0 = 6, y0 = 6, w = 52, h = 52
            var bg = ctx.createLinearGradient(0, y0, 0, y0 + h)
            bg.addColorStop(0, "#63a9ff")
            bg.addColorStop(1, "#3574f8")
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.moveTo(x0 + r, y0)
            ctx.lineTo(x0 + w - r, y0)
            ctx.quadraticCurveTo(x0 + w, y0, x0 + w, y0 + r)
            ctx.lineTo(x0 + w, y0 + h - r)
            ctx.quadraticCurveTo(x0 + w, y0 + h, x0 + w - r, y0 + h)
            ctx.lineTo(x0 + r, y0 + h)
            ctx.quadraticCurveTo(x0, y0 + h, x0, y0 + h - r)
            ctx.lineTo(x0, y0 + r)
            ctx.quadraticCurveTo(x0, y0, x0 + r, y0)
            ctx.closePath()
            ctx.fill()

            // Frosted display glass pane inside tile
            ctx.fillStyle = "rgba(255, 255, 255, 0.32)"
            ctx.strokeStyle = "rgba(255, 255, 255, 0.65)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(13, 13, 38, 30, 6, 6)
            ctx.fill()
            ctx.stroke()

            // Mini window tiles inside display
            ctx.fillStyle = "rgba(255, 255, 255, 0.55)"
            ctx.fillRect(17, 18, 14, 9)
            ctx.fillRect(34, 18, 13, 17)
            ctx.fillRect(17, 30, 10, 6)

            // Foreground person silhouette
            var person = ctx.createLinearGradient(0, 26, 0, 52)
            person.addColorStop(0, "#24378b")
            person.addColorStop(1, "#0d1b5c")
            ctx.fillStyle = person
            ctx.beginPath()
            ctx.arc(32, 33, 6.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(20, 51)
            ctx.quadraticCurveTo(20, 41, 32, 41)
            ctx.quadraticCurveTo(44, 41, 44, 51)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 104
        y: 20
        width: 400
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 104
        y: 44
        width: 400
        height: 48
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        wrapMode: Text.WordWrap
    }

    Text {
        x: 104
        y: 100
        width: 86
        height: 16
        text: "Allow user to:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 1: Control my screen
    Item {
        x: 195
        y: 100
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.allowControl ? root.radioOnBg : root.radioOffBg

            Rectangle {
                visible: root.allowControl
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDotInk
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Control my screen"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.allowControl = true
        }
    }

    Text {
        x: 216
        y: 119
        width: 290
        height: 14
        text: "User can take full control of your computer."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 2: Observe my screen
    Item {
        x: 195
        y: 149
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: !root.allowControl ? root.radioOnBg : root.radioOffBg

            Rectangle {
                visible: !root.allowControl
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDotInk
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Observe my screen"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.allowControl = false
        }
    }

    Text {
        x: 216
        y: 168
        width: 290
        height: 14
        text: "User can view your screen but not control it."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    // Bottom buttons
    Rectangle {
        x: 20
        y: 202
        width: 119
        height: 24
        radius: 6
        color: blkMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Block This User"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: blkMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.blockUserClicked()
        }
    }

    Rectangle {
        x: 354.5
        y: 202
        width: 69.5
        height: 24
        radius: 6
        color: decMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Decline"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: decMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.declined()
        }
    }

    Rectangle {
        x: 436
        y: 202
        width: 67
        height: 24
        radius: 6
        color: accMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Accept"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: accMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.allowControl)
        }
    }
}
