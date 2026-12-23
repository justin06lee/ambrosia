import QtQuick
import Ambrosia

// macOS 27.3 syncuid.app RebuildDatabaseWarning.nib (477x150):
// Sync database inconsistency repair notification sheet with Help button and OK.
Item {
    id: root
    implicitWidth: 477
    implicitHeight: 150

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "<do not localize> Inconsistencies in your data were detected and have been repaired. asdfasdf "
        : "Inconsistencies in your sync data were detected and have been repaired."
    property string detailText: matchNib
        ? "<do not localize> Inconsistencies in your data were detected and have been repaired. asdfasdf "
        : "Your sync database has been rebuilt automatically. No further action is needed."

    signal helpClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia glossy amber circular sync emblem (64x64 at x=20, y=15).
    Canvas {
        id: syncIcon
        x: 20
        y: 15
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            var cx = 32, cy = 31.5, r = 27.5
            ctx.beginPath()
            ctx.arc(cx, cy + 1.5, r, 0, Math.PI * 2)
            ctx.fillStyle = isDark ? "rgba(0,0,0,0.45)" : "rgba(0,0,0,0.22)"
            ctx.fill()

            var orbGrad = ctx.createLinearGradient(cx, cy - r, cx, cy + r)
            orbGrad.addColorStop(0.0, "#f5933b")
            orbGrad.addColorStop(0.48, "#f0720c")
            orbGrad.addColorStop(0.82, "#ee830d")
            orbGrad.addColorStop(1.0, "#f5bc3b")
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.fillStyle = orbGrad
            ctx.fill()

            ctx.lineWidth = 1.2
            ctx.strokeStyle = "#c95b04"
            ctx.stroke()

            ctx.save()
            ctx.beginPath()
            ctx.arc(cx, cy, r - 1.5, 0, Math.PI * 2)
            ctx.clip()
            var gloss = ctx.createLinearGradient(cx, cy - r, cx, cy + 2)
            gloss.addColorStop(0.0, "rgba(255,248,236,0.82)")
            gloss.addColorStop(0.55, "rgba(255,212,165,0.24)")
            gloss.addColorStop(1.0, "rgba(255,190,120,0.0)")
            ctx.beginPath()
            ctx.ellipse(cx - 23, cy - 27, 46, 26)
            ctx.fillStyle = gloss
            ctx.fill()
            ctx.restore()

            ctx.strokeStyle = "#ffffff"
            ctx.fillStyle = "#ffffff"
            ctx.lineWidth = 6.2
            ctx.lineCap = "butt"

            ctx.beginPath()
            ctx.arc(cx, cy, 15.5, Math.PI, -0.32, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx + 18.2, cy - 14.5)
            ctx.lineTo(cx + 18.2, cy - 2.0)
            ctx.lineTo(cx + 5.7, cy - 2.0)
            ctx.closePath()
            ctx.fill()

            ctx.beginPath()
            ctx.arc(cx, cy, 15.5, 0, Math.PI - 0.32, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx - 18.2, cy + 14.5)
            ctx.lineTo(cx - 18.2, cy + 2.0)
            ctx.lineTo(cx - 5.7, cy + 2.0)
            ctx.closePath()
            ctx.fill()

            ctx.restore()
        }
    }

    Text {
        x: 106
        y: 17
        width: 354
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    Text {
        x: 106
        y: 64
        width: 354
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // Help button (?)
    Rectangle {
        x: 18.5
        y: 110
        width: 24
        height: 24
        radius: 12
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    // OK button
    Rectangle {
        x: 381
        y: 110
        width: 82
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
