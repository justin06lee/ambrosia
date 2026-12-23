// SafariPasswordBreachCard.qml — macOS 27.3 Safari Start Page Compromised Password Warning card
// Nib: Safari.framework/StartPagePasswordBreachWarningCollectionViewItem.nib (747x103)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 747
    implicitHeight: 103
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string heading: "Compromised Password"
    property string detail: "Your \"example.com\" password has been seen in a data leak, putting your account at risk.\nSafari can help you re-secure your account."

    readonly property color bgColor: dark ? "#282828" : "#f0f0f0"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color warnYellow: "#ffcc00"

    color: bgColor

    // Original Ambrosia rounded caution triangle emblem
    Canvas {
        id: warnIcon
        x: 22; y: 28; width: 50.5; height: 45
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.warnYellow
            ctx.beginPath()
            ctx.moveTo(21.4, 5.2)
            ctx.quadraticCurveTo(25.25, -1.2, 29.1, 5.2)
            ctx.lineTo(48.2, 37.5)
            ctx.quadraticCurveTo(51.4, 43.2, 44.6, 43.2)
            ctx.lineTo(5.9, 43.2)
            ctx.quadraticCurveTo(-0.9, 43.2, 2.3, 37.5)
            ctx.closePath()
            ctx.fill()

            // Exclamation stem & dot
            ctx.fillStyle = root.bgColor
            ctx.beginPath()
            ctx.roundedRect(23.1, 14.5, 4.3, 15.2, 2.15, 2.15)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(25.25, 35.0, 2.5, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { warnIcon.requestPaint() }
        }
    }

    Text {
        x: 89; y: 20; width: 610
        text: root.matchNib ? "Compromised Password - do not localize" : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.DemiBold
        color: root.labelColor
    }

    Text {
        x: 87; y: 46; width: 612
        wrapMode: Text.WordWrap
        text: root.matchNib
              ? "Your \"example.com\" password has been seen in a data leak, putting your account at risk.\nSafari can help you re-secure your account. - do not localize"
              : root.detail
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.labelColor
    }
}
