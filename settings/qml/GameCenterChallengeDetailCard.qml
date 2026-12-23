import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardChallengeDetailViewController_OSX.nib (280x370).
Item {
    id: root
    implicitWidth: 280
    implicitHeight: 370
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Title Label"
    property string descriptionText: "Description Label"
    property string fromText: "From Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color ringColor: dark ? "#545353" : "#cccccc"
    readonly property color trophyColor: dark ? "#6e6d6d" : "#a9a9a9"

    onDarkChanged: trophyCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia circular trophy emblem (x=120, y=20, 40x40)
    Canvas {
        id: trophyCanvas
        x: 120; y: 20; width: 40; height: 40
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.ringColor.toString()
            ctx.lineWidth = 2.6
            ctx.beginPath(); ctx.arc(20, 20, 16.0, 0, Math.PI * 2); ctx.stroke()

            ctx.fillStyle = root.trophyColor.toString()
            ctx.strokeStyle = root.trophyColor.toString()
            // Cup body
            ctx.beginPath()
            ctx.moveTo(13.5, 11.5); ctx.lineTo(26.5, 11.5)
            ctx.lineTo(25.5, 18.0)
            ctx.quadraticCurveTo(24.5, 22.8, 20.0, 23.2)
            ctx.quadraticCurveTo(15.5, 22.8, 14.5, 18.0)
            ctx.closePath(); ctx.fill()

            // Side handles
            ctx.lineWidth = 1.6
            ctx.beginPath(); ctx.arc(13.5, 15.2, 2.8, Math.PI * 0.5, Math.PI * 1.5, false); ctx.stroke()
            ctx.beginPath(); ctx.arc(26.5, 15.2, 2.8, -Math.PI * 0.5, Math.PI * 0.5, false); ctx.stroke()

            // Stem and pedestal
            ctx.fillRect(18.6, 22.8, 2.8, 3.6)
            ctx.beginPath()
            ctx.moveTo(15.0, 28.5); ctx.lineTo(25.0, 28.5)
            ctx.lineTo(23.5, 26.2); ctx.lineTo(16.5, 26.2)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 18; y: 80; width: 244; height: 21
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 18
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 108; width: 244; height: 16
        text: root.descriptionText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 134; width: 244; height: 14
        text: root.fromText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }
}
