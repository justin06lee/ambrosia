import QtQuick
import Ambrosia

// Image Capture / Photos camera import workspace toolbar & viewport (macOS 27.3 CameraBackgroundView, 1059x605).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int viewMode: 1 // 0: list, 1: grid
    property string importTarget: "Item 1"
    property string statusText: root.matchNib ? "Label" : "0 items"
    property real zoomLevel: 0.16

    signal rotateRequested()
    signal deleteRequested()
    signal importSelectedRequested()
    signal importAllRequested()

    implicitWidth: 1059
    implicitHeight: 605
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color segActiveBg: root.dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color trackBg: root.dark ? "#393838" : "#e6e6e6"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Content viewport slot (1059x553)
    Item {
        id: mediaSlot
        x: 0
        y: 0
        width: 1059
        height: 553
    }

    // View mode segmented control (list / grid, 64x24)
    Item {
        x: 20
        y: 561
        width: 64
        height: 24

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.ctrlBg
        }

        Rectangle {
            x: root.viewMode === 0 ? 0 : 32
            y: 0
            width: 32
            height: 24
            radius: 6
            color: root.segActiveBg
        }

        // List icon (left)
        Canvas {
            x: 0
            y: 0
            width: 32
            height: 24
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.ctrlInk
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                var ys = [8.5, 12.0, 15.5]
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath()
                    ctx.arc(10.5, ys[i], 0.9, 0, Math.PI * 2)
                    ctx.fill()
                    ctx.beginPath()
                    ctx.moveTo(13.5, ys[i])
                    ctx.lineTo(22.0, ys[i])
                    ctx.stroke()
                }
            }
            MouseArea { anchors.fill: parent; onClicked: root.viewMode = 0 }
        }

        // Grid icon (right)
        Canvas {
            x: 32
            y: 0
            width: 32
            height: 24
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.15
                var xs = [10.5, 17.0]
                var ys = [6.5, 13.0]
                for (var r = 0; r < 2; r++) {
                    for (var c = 0; c < 2; c++) {
                        ctx.beginPath()
                        ctx.roundedRect(xs[c], ys[r], 4.5, 4.5, 0.8, 0.8)
                        ctx.stroke()
                    }
                }
            }
            MouseArea { anchors.fill: parent; onClicked: root.viewMode = 1 }
        }
    }

    // Rotate button (32x24)
    Rectangle {
        x: 92
        y: 561
        width: 32
        height: 24
        radius: 6
        color: root.ctrlBg

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.roundedRect(11.0, 9.5, 9.0, 8.5, 1.5, 1.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(15.5, 9.5)
                ctx.lineTo(15.5, 6.5)
                ctx.lineTo(19.5, 6.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(17.8, 4.7)
                ctx.lineTo(19.8, 6.5)
                ctx.lineTo(17.8, 8.3)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; onClicked: root.rotateRequested() }
    }

    // Delete button (32x24)
    Rectangle {
        x: 132
        y: 561
        width: 32
        height: 24
        radius: 6
        color: root.ctrlBg

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(10.5, 7.5)
                ctx.lineTo(21.5, 7.5)
                ctx.moveTo(13.8, 7.5)
                ctx.lineTo(13.8, 5.8)
                ctx.lineTo(18.2, 5.8)
                ctx.lineTo(18.2, 7.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.roundedRect(11.8, 7.5, 8.4, 10.5, 1.2, 1.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(14.5, 10.0); ctx.lineTo(14.5, 15.5)
                ctx.moveTo(17.5, 10.0); ctx.lineTo(17.5, 15.5)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; onClicked: root.deleteRequested() }
    }

    Text {
        x: 172
        y: 565
        text: "Import To:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Import target popup (84x24)
    Rectangle {
        x: 242
        y: 561
        width: 84
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.importTarget
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 5.3); ctx.lineTo(5.0, 2.5); ctx.lineTo(8.0, 5.3)
                ctx.moveTo(2.0, 8.7); ctx.lineTo(5.0, 11.5); ctx.lineTo(8.0, 8.7)
                ctx.stroke()
            }
        }
    }

    // Import & Import All buttons
    Rectangle {
        x: 884.5
        y: 561
        width: 64
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Import"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea { anchors.fill: parent; onClicked: root.importSelectedRequested() }
    }

    Rectangle {
        x: 956.5
        y: 561
        width: 82.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Import All"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea { anchors.fill: parent; onClicked: root.importAllRequested() }
    }

    // Centered bottom status label
    Text {
        x: 0
        y: 589
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.statusText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Bottom-right thumbnail zoom slider (x=911, y=591, w=128, h=14)
    Item {
        x: 911
        y: 591
        width: 128
        height: 14

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: 4
            radius: 2
            color: root.trackBg
        }

        Rectangle {
            x: 0
            y: 5
            width: Math.max(4, Math.round(root.zoomLevel * (parent.width - 18) + 9))
            height: 4
            radius: 2
            color: root.trackFill
        }

        Rectangle {
            x: Math.round(root.zoomLevel * (parent.width - 18))
            y: 1
            width: 18
            height: 12
            radius: 6
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                root.zoomLevel = Math.max(0, Math.min(1, (m.x - 9) / (width - 18)))
            }
        }
    }
}
