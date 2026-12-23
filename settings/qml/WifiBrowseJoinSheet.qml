import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreWLANKit.framework/CWBrowseDialog_SL.nib (450x330).
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "<Title>"
    property string descriptionText: "<Description>"
    property string statusText: "<Status message>"
    signal helpClicked()
    signal cancelRequested()
    signal joinRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    onDarkChanged: wifiCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia azure Wi-Fi signal waves emblem (64x64).
    Canvas {
        id: wifiCanvas
        x: 24; y: 16; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 32, cy = 54
            ctx.strokeStyle = "#007aff"
            ctx.lineCap = "butt"
            ctx.lineWidth = 7.2
            ctx.beginPath(); ctx.arc(cx, cy, 38.5, -Math.PI * 0.76, -Math.PI * 0.24); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 25.0, -Math.PI * 0.76, -Math.PI * 0.24); ctx.stroke()
            ctx.fillStyle = "#007aff"
            ctx.beginPath()
            ctx.moveTo(cx, cy + 2)
            ctx.arc(cx, cy + 2, 13.5, -Math.PI * 0.75, -Math.PI * 0.25)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 106; y: 20; width: 324; height: 17
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 106; y: 45; width: 324; height: 14
        text: root.descriptionText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // 19pt alternating zebra network list well (x=106, y=92, 324x154) with 17pt scroller gutter
    Rectangle {
        x: 106; y: 92; width: 324; height: 154
        color: root.rowEven
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Column {
            x: 1; y: 1; width: 305
            Repeater {
                model: 8
                delegate: Rectangle {
                    required property int index
                    width: 305
                    height: 19
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    Text {
        x: 45; y: 259; width: 385; height: 14
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 17.5; y: 287; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 278; y: 286; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 360; y: 286; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Join"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.joinRequested() }
    }
}
