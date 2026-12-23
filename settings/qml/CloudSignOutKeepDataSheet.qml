import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/MMSignoutSheet.nib (484x352).
Item {
    id: root
    implicitWidth: 484
    implicitHeight: 352
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Do you want to keep a copy of your iCloud data on this Mac before signing out?"
    property string bodyText: "If you don\u2019t keep a copy, your data will be removed from this Mac but will still be available on other devices using iCloud."
    signal cancelRequested()
    signal keepCopyRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    onDarkChanged: badgeCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia amber caution triangle (64x64) + sky-blue cloud badge (32x32).
    Canvas {
        id: badgeCanvas
        x: 12; y: 12; width: 66; height: 66
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Caution triangle with light metallic rim
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(31, 9)
            ctx.lineTo(57, 54)
            ctx.lineTo(5, 54)
            ctx.closePath()
            ctx.fillStyle = "#f2f2f2"
            ctx.lineWidth = 6
            ctx.strokeStyle = "#f2f2f2"
            ctx.stroke()
            ctx.fill()

            var grad = ctx.createLinearGradient(0, 10, 0, 56)
            grad.addColorStop(0.0, "#ffd426")
            grad.addColorStop(1.0, "#e5a500")
            ctx.beginPath()
            ctx.moveTo(31, 12)
            ctx.lineTo(53.5, 51.5)
            ctx.lineTo(8.5, 51.5)
            ctx.closePath()
            ctx.fillStyle = grad
            ctx.fill()

            // Exclamation mark
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(28.7, 23, 4.6, 17, 2.3, 2.3)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(31, 45.5, 2.5, 0, Math.PI * 2)
            ctx.fill()

            // Lower-right sky-blue cloud emblem (offset 32, 32)
            var cg = ctx.createLinearGradient(0, 39, 0, 60)
            cg.addColorStop(0.0, "#5cc8ff")
            cg.addColorStop(1.0, "#2388f5")
            ctx.fillStyle = cg
            ctx.beginPath()
            ctx.arc(41, 52.5, 6.2, Math.PI * 0.5, Math.PI * 1.55)
            ctx.arc(49.5, 46.5, 8.2, Math.PI * 1.05, Math.PI * 1.92)
            ctx.arc(57.5, 52.5, 6.0, Math.PI * 1.55, Math.PI * 0.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 84; y: 16; width: 380; height: 34
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    Text {
        x: 84; y: 56; width: 380; height: 34
        text: root.bodyText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // Zebra-striped 40pt row table well (x=84, y=96, 380x193)
    Rectangle {
        x: 84; y: 96; width: 380; height: 193
        color: root.rowEven
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Column {
            x: 1; y: 1; width: 378
            Repeater {
                model: 5
                delegate: Rectangle {
                    required property int index
                    width: 378
                    height: index < 4 ? 40 : 31
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    Rectangle {
        x: 284.5; y: 308; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 362.5; y: 308; width: 100.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Keep a Copy"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.keepCopyRequested() }
    }
}
