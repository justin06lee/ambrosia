import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreServicesUIAgent.app ChooseAppHandlerAccessoryView.nib (640x64)
// Open-panel accessory bar for choosing an application handler.
Item {
    id: root
    implicitWidth: 640
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string enableLabel: "Enable:"
    property var filterOptions: ["Recommended Applications", "All Applications"]
    property int selectedIndex: 0
    property string warningText: "DNT It\u2019s not known if this application can open \u201c%@\u201d."
    property bool showWarning: true

    signal filterChanged(int index)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color popupText: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color chevronColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 178.5
        y: 12
        width: 49
        height: 16
        text: root.enableLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // NSPopUpButton (233.5, 8, 226x24, r=6)
    Rectangle {
        id: popBtn
        x: 233.5
        y: 8
        width: 226
        height: 24
        radius: 6
        color: popMa.pressed ? root.popupPressed : root.popupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.filterOptions[root.selectedIndex] || ""
            color: root.popupText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 5.2)
                ctx.lineTo(5.0, 2.4)
                ctx.lineTo(7.8, 5.2)
                ctx.moveTo(2.2, 8.8)
                ctx.lineTo(5.0, 11.6)
                ctx.lineTo(7.8, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: {
                root.selectedIndex = (root.selectedIndex + 1) % root.filterOptions.length
                root.filterChanged(root.selectedIndex)
            }
        }
    }

    // Warning icon + text row
    Item {
        visible: root.showWarning
        x: 170.5
        y: 40
        width: 299
        height: 16

        // Original Ambrosia 16x16 caution triangle vector icon
        Canvas {
            x: 0
            y: 0
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.antialiasing = true

                var g = ctx.createLinearGradient(0, 1.5, 0, 14.5)
                g.addColorStop(0, "#ffd84d")
                g.addColorStop(1, "#e6a800")

                ctx.fillStyle = g
                ctx.strokeStyle = "#f2f2f2"
                ctx.lineWidth = 1.2
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(8, 1.8)
                ctx.lineTo(14.6, 13.6)
                ctx.lineTo(1.4, 13.6)
                ctx.closePath()
                ctx.fill()
                ctx.stroke()

                // Exclamation mark
                ctx.fillStyle = "#ffffff"
                ctx.fillRect(7.35, 5.4, 1.3, 4.4)
                ctx.beginPath()
                ctx.arc(8, 11.5, 0.85, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        Text {
            x: 18
            y: 1
            width: 283
            height: 14
            text: root.warningText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
    }
}
