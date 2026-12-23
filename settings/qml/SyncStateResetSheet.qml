import QtQuick
import Ambrosia

// macOS 27.3 syncuid.app MobileMeReset.nib (631x202):
// Sync state changed reset sheet with action popup, dataclass table well, Show Options, Cancel, and Sync.
Item {
    id: root
    implicitWidth: 631
    implicitHeight: 202

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "<<Do Not Localize>>This computer's sync state has changed."
        : "This computer's sync state has changed."
    property string detailText: matchNib
        ? "<<Do Not Localize>> You might be syncing this data for the first time, or your sync information might have been reset."
        : "You might be syncing this data for the first time, or your sync information might have been reset."
    property string selectedAction: matchNib ? "" : "Merge the data on this computer"
    property bool optionsExpanded: false

    signal helpClicked()
    signal toggleOptionsClicked()
    signal cancelClicked()
    signal syncClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color grooveDark: dark ? "#161616" : "#bbbbbb"
    readonly property color grooveLight: dark ? "#343434" : "#ffffff"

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
        x: 93
        y: 15
        width: 520
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 93
        y: 40
        width: 520
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    Text {
        x: 93
        y: 83
        width: 86
        text: "For this sync:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    // NSPopUpButton (x=177, y=80, w=287, h=24)
    Rectangle {
        x: 177
        y: 80
        width: 287
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.selectedAction
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2)
                ctx.lineTo(7.0, 2.2)
                ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8)
                ctx.lineTo(7.0, 11.8)
                ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }
    }

    // NSBezelBorder (NSGrooveBorder) ScrollView well (x=20, y=107, w=591, h=43)
    Item {
        x: 20
        y: 107
        width: 591
        height: 43

        // Inner highlight bevel (shifted +1, +1)
        Rectangle {
            x: 1
            y: 1
            width: 590
            height: 42
            color: "transparent"
            border.width: 1
            border.color: root.grooveLight
        }
        // Outer dark groove border
        Rectangle {
            x: 0
            y: 0
            width: 590
            height: 42
            color: "transparent"
            border.width: 1
            border.color: root.grooveDark
        }
        // Table well interior
        Rectangle {
            x: 2
            y: 2
            width: 587
            height: 39
            color: root.wellBg
        }
    }

    // Help button (?)
    Rectangle {
        x: 17.5
        y: 161.5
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

    // Show Options button
    Rectangle {
        x: 45
        y: 162
        width: 127
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.optionsExpanded ? "Hide Options" : "Show Options"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.optionsExpanded = !root.optionsExpanded
                root.toggleOptionsClicked()
            }
        }
    }

    // Cancel button
    Rectangle {
        x: 403
        y: 162
        width: 106.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Sync button
    Rectangle {
        x: 510
        y: 162
        width: 107
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Sync"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.syncClicked()
        }
    }
}
