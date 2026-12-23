import QtQuick
import Ambrosia

// Wallet pass viewer & carousel sheet (macOS 27.3 PKPassViewerViewController, 346x500).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string passTitle: "Pass"
    property string passNote: "Review pass details before adding to Wallet."

    signal closed()
    signal previousPass()
    signal nextPass()
    signal cancelled()
    signal addToWallet()

    implicitWidth: 346
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color titleInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color segDiv: root.dark ? "#646363" : "#b4b4b4"
    readonly property color closeRim: root.dark ? "#636262" : "#afafaf"
    readonly property color closeInk: root.dark ? "#b0b0b0" : "#5e5e5e"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Circular close/dismiss icon button (x=4, y=4, w=14, h=14)
    Canvas {
        x: 4
        y: 4
        width: 14
        height: 14
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.arc(7, 7, 6.2, 0, Math.PI * 2)
            ctx.strokeStyle = root.closeRim
            ctx.lineWidth = 0.85
            ctx.stroke()

            ctx.strokeStyle = root.closeInk
            ctx.lineWidth = 1.2
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(4.4, 4.4); ctx.lineTo(9.6, 9.6)
            ctx.moveTo(9.6, 4.4); ctx.lineTo(4.4, 9.6)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closed()
        }
    }

    // Centered top title (x=25, y=3, w=296, h=16)
    Text {
        x: 25
        y: 3
        width: 296
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Label" : root.passTitle
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Subtle left & right carousel scroll-edge shadows (x=8..14 & x=332..338, y=12..442)
    Canvas {
        x: 8
        y: 12
        width: 6
        height: 430
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 0, width, 0)
            g.addColorStop(0.0, root.dark ? "#171616" : "#a3a3a3")
            g.addColorStop(0.25, root.dark ? "#1f1d1d" : "#d9d9d9")
            g.addColorStop(0.55, root.dark ? "#222020" : "#efefef")
            g.addColorStop(1.0, root.dark ? "#242222" : "#ffffff")
            ctx.fillStyle = g
            ctx.fillRect(0, 0, width, height)
        }
    }

    Canvas {
        x: 332
        y: 12
        width: 6
        height: 430
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 0, width, 0)
            g.addColorStop(0.0, root.dark ? "#242222" : "#ffffff")
            g.addColorStop(0.45, root.dark ? "#222020" : "#efefef")
            g.addColorStop(0.75, root.dark ? "#1f1d1d" : "#d9d9d9")
            g.addColorStop(1.0, root.dark ? "#171616" : "#a3a3a3")
            ctx.fillStyle = g
            ctx.fillRect(0, 0, width, height)
        }
    }

    // Centered footer caption (x=8, y=443, w=330, h=14)
    Text {
        x: 8
        y: 443
        width: 330
        height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Multiline Label" : root.passNote
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Bottom left < | > segmented pass stepper (x=10, y=467, w=57, h=24)
    Rectangle {
        x: 10
        y: 467
        width: 57
        height: 24
        radius: 6
        color: root.btnBg

        Rectangle {
            x: 28
            y: 4.5
            width: 1
            height: 15
            color: root.segDiv
        }

        Canvas {
            x: 0; y: 0; width: 28; height: 24
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(16.2, 7.6); ctx.lineTo(11.6, 12.0); ctx.lineTo(16.2, 16.4)
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.previousPass() }
        }

        Canvas {
            x: 29; y: 0; width: 28; height: 24
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(11.8, 7.6); ctx.lineTo(16.4, 12.0); ctx.lineTo(11.8, 16.4)
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.nextPass() }
        }
    }

    // Cancel button (x=105, y=467, w=83, h=24)
    Rectangle {
        x: 105
        y: 467
        width: 83
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Add to Wallet button (x=200, y=467, w=136, h=24)
    Rectangle {
        x: 200
        y: 467
        width: 136
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Add to Wallet"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addToWallet()
        }
    }
}
