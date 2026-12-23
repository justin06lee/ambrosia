// ChallengeRecipientBar.qml — macOS 27.3 Game Center challenge recipient input row
// Nib: GameCenterUI.framework/GKComposeRecipientView-view-386x20 (386x20)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 386
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string recipientLabel: "To:"
    property string placeholderText: "Friends and Contacts"
    property alias text: recipientInput.text
    signal addRecipientClicked()

    color: isDark ? "#242222" : "#ffffff"

    onIsDarkChanged: addCanvas.requestPaint()

    Text {
        x: 0
        y: 1.5
        text: root.recipientLabel
        color: root.isDark ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        x: 29.5
        y: 1.5
        visible: recipientInput.text.length === 0
        text: root.placeholderText
        color: root.isDark ? "#adadad" : "#8a8a8a"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    TextInput {
        id: recipientInput
        x: 29.5
        y: 1.5
        width: 334
        height: 17
        color: root.isDark ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 13
        selectByMouse: true
        clip: true
    }

    Canvas {
        id: addCanvas
        x: 370.5
        y: 1
        width: 15
        height: 15
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.isDark ? "#e5e5e5" : "#262626"
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(7.25, 7.0, 6.0, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(4.25, 7.0)
            ctx.lineTo(10.25, 7.0)
            ctx.moveTo(7.25, 4.0)
            ctx.lineTo(7.25, 10.0)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addRecipientClicked()
        }
    }
}
