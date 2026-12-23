// FeedbackFollowupBar.qml — macOS 27.3 Feedback Assistant follow-up request reply action bar
// Nib: Feedback Assistant.app/FBAFollowupRequestViewController-view-522x72 (522x72)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 522
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string headingText: ""
    property string bodyText: ""

    signal replyClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color replyInk: dark ? "#0a67d1" : "#579eff"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text { x: 0; y: 0; width: 522; text: root.headingText; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 0; y: 24; width: 522; text: root.bodyText; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Item {
        x: 0; y: 56; width: 185; height: 16
        Canvas {
            id: fbaArrow
            x: 0; y: 1.5; width: 17; height: 14
            Connections { target: root; function onDarkChanged() { fbaArrow.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.replyInk
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 2.5); ctx.lineTo(1.8, 6.2); ctx.lineTo(6.2, 9.9)
                ctx.moveTo(2.4, 6.2); ctx.lineTo(9.0, 6.2)
                ctx.quadraticCurveTo(14.0, 6.2, 14.0, 11.2)
                ctx.stroke()
            }
        }
        Text {
            x: 24.5; y: 0
            text: "Reply to Apple Feedback"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.replyInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.replyClicked() }
    }
}
