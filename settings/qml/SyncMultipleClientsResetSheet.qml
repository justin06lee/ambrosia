import QtQuick
import Ambrosia

// macOS 27.3 syncuid.app MultiplePushers.nib (456x202):
// Multiple sync client reset conflict sheet with resolution popup, Cancel Sync, and Proceed.
Item {
    id: root
    implicitWidth: 456
    implicitHeight: 202

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "<do not localize> More than one client has asked to reset you asdasdfadsfasdf asdfasdf asdfasdfasdf adsfasdfasdf asdfasdfads"
        : "More than one application has requested to reset your synced information."
    property string detailText: matchNib
        ? "<do not localize> More than one client has asked to reset you asdasdfadsfasdf asdfasdf asdfasdfasdf "
        : "Choose which application should supply the replacement data for this sync."
    property string selectedClient: matchNib ? "<do not localize> dfasdf" : "Contacts"

    signal helpClicked()
    signal cancelSyncClicked()
    signal proceedClicked()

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
        x: 105
        y: 20
        width: 332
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
        x: 105
        y: 79
        width: 332
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // NSPopUpButton (x=103, y=121, w=335, h=24)
    Rectangle {
        x: 103
        y: 121
        width: 335
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 34
            text: root.selectedClient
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

    // Help button (?)
    Rectangle {
        x: 18.5
        y: 162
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

    // Cancel Sync button
    Rectangle {
        x: 236
        y: 162
        width: 114.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel Sync"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelSyncClicked()
        }
    }

    // Proceed button
    Rectangle {
        x: 351
        y: 162
        width: 90
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Proceed"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.proceedClicked()
        }
    }
}
