// ConnectedUsersShutdownAlert.qml — Connected file-sharing user shutdown confirmation alert
// Reference: macOS 27.3 ConnectedUsers.nib (260×284 pt)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 260
    implicitHeight: 284
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string titleText: "There is a user sharing this computer. If you shut down they will be disconnected."
    property string messageText: "Click Shut Down to disconnect the user and shut down the computer."
    property string primaryLabel: "Shut Down"
    property string cancelLabel: "Cancel"

    signal shutDownClicked()
    signal cancelClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color badgeColor: "#969899"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#434141" : "#dbdbdb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: powerBadge.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Power icon circle badge
    Canvas {
        id: powerBadge
        x: 98.5
        y: 21
        width: 63
        height: 63
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = width / 2
            var cy = height / 2
            ctx.fillStyle = root.badgeColor
            ctx.beginPath()
            ctx.arc(cx, cy, 31, 0, Math.PI * 2)
            ctx.fill()

            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            // Open power ring
            ctx.beginPath()
            ctx.arc(cx, cy + 1.0, 16.5, -Math.PI / 2 + 0.42, Math.PI * 1.5 - 0.42, false)
            ctx.stroke()
            // Top vertical power stem
            ctx.beginPath()
            ctx.moveTo(cx, cy - 19.5)
            ctx.lineTo(cx, cy - 0.5)
            ctx.stroke()
        }
    }

    Text {
        x: 20
        y: 105
        width: 220
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 1.07
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
    }

    Text {
        x: 18
        y: 162
        width: 224
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 1.10
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }

    // Primary pill button: Shut Down
    Rectangle {
        x: 16
        y: 206
        width: 228
        height: 28
        radius: 14
        color: shutDownArea.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.primaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: shutDownArea
            anchors.fill: parent
            onClicked: root.shutDownClicked()
        }
    }

    // Secondary pill button: Cancel
    Rectangle {
        x: 16
        y: 240
        width: 228
        height: 28
        radius: 14
        color: cancelArea.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }
}
