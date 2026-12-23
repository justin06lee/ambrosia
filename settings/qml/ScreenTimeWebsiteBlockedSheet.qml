import QtQuick
import Ambrosia

// macOS 27.3 ParentalControls.app SingleRestriction.nib (477x154):
// Screen Time single-website restriction sheet with badged folder emblem, URL, Add Website, and OK.
Item {
    id: root
    implicitWidth: 477
    implicitHeight: 154

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<NO LOC>" : "Restricted Website"
    property string urlText: matchNib ? "<URL NO LOC>" : "https://example.org"
    property string noticeText: "Screen Time restricts access to secure websites. To add this website to your approved list, click Add Website."

    signal addWebsiteClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 + 32x32 badged folder emblem (x=20, y=20)
    Canvas {
        x: 20
        y: 20
        width: 72
        height: 72
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            function drawFolder(ox, oy, scale) {
                ctx.save()
                ctx.translate(ox, oy)
                ctx.scale(scale, scale)
                ctx.fillStyle = "#48b6ee"
                ctx.beginPath()
                ctx.roundedRect(3, 8, 22, 12, 3, 3)
                ctx.fill()
                ctx.beginPath()
                ctx.roundedRect(3, 12, 58, 42, 4.5, 4.5)
                ctx.fill()

                var grad = ctx.createLinearGradient(0, 17, 0, 55)
                grad.addColorStop(0.0, "#66cdfc")
                grad.addColorStop(1.0, "#47baf3")
                ctx.fillStyle = grad
                ctx.beginPath()
                ctx.roundedRect(3, 17, 58, 37, 4.5, 4.5)
                ctx.fill()

                ctx.beginPath()
                ctx.arc(10, 52, 8.5, 0, Math.PI * 2)
                ctx.fillStyle = isDark ? "#e6e6e6" : "#ffffff"
                ctx.fill()
                ctx.lineWidth = 0.8
                ctx.strokeStyle = isDark ? "rgba(0,0,0,0.4)" : "rgba(0,0,0,0.22)"
                ctx.stroke()

                ctx.fillStyle = "#1a1a1a"
                ctx.beginPath()
                ctx.moveTo(6.8, 56.2)
                ctx.quadraticCurveTo(6.8, 50.8, 10.6, 50.4)
                ctx.lineTo(10.6, 48.2)
                ctx.lineTo(14.5, 51.3)
                ctx.lineTo(10.6, 54.4)
                ctx.lineTo(10.6, 52.3)
                ctx.quadraticCurveTo(8.2, 52.5, 7.6, 56.2)
                ctx.closePath()
                ctx.fill()
                ctx.restore()
            }

            drawFolder(0, 0, 1.0)
            drawFolder(37, 37, 0.5)
        }
    }

    Text {
        x: 108
        y: 20
        width: 349
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 111
        y: 44
        width: 347
        text: root.urlText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    Text {
        x: 111
        y: 66
        width: 347
        text: root.noticeText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Add Website button (x=260, y=111, w=101, h=24)
    Rectangle {
        x: 260
        y: 111
        width: 101
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Add Website"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addWebsiteClicked()
        }
    }

    // OK button (x=373, y=111, w=84, h=24)
    Rectangle {
        x: 373
        y: 111
        width: 84
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
