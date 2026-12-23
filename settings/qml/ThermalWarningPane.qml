// ThermalWarningPane.qml — macOS 27.3 ThermalTrap over-temperature warning view
// Nib: ThermalTrap.app/TrapViewController (420x372)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 372
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string headingText: "Temperature"
    property string detailText: "Your Mac needs to cool down before you can use it."

    // Crisp vector thermometer (26x111 at x: 196.5, y: 63)
    Canvas {
        id: thermoCv
        x: 196.5; y: 63; width: 26; height: 112
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // White upper glass stem (x=7..19, y=0.5..22.5, top semicircle r=6)
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.arc(13.0, 6.5, 6.0, Math.PI, 0)
            ctx.lineTo(19.0, 22.5)
            ctx.lineTo(7.0, 22.5)
            ctx.closePath()
            ctx.fill()

            // Red mercury column (x=7..19, y=22.5..98) + circular bulb (cx=13, cy=98, r=13)
            ctx.fillStyle = "#ec1c23"
            ctx.fillRect(7.0, 22.5, 12.0, 75.5)
            ctx.beginPath()
            ctx.arc(13.0, 98.0, 13.0, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 90; y: 203; width: 240; height: 43
        text: root.headingText
        font.family: Theme.uiFont; font.pixelSize: 36; font.weight: Font.Light
        color: "#ffffff"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 97; y: 262; width: 226
        text: root.detailText
        font.family: Theme.uiFont; font.pixelSize: 16
        color: "#ffffff"
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }
}
