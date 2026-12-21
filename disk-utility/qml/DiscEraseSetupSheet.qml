import QtQuick
import Ambrosia

// Disc Erase Setup sheet, pixel-matched to macOS 27.3
// DiscRecordingUI.framework EraseSetup.nib (472×171 pt).
Rectangle {
    id: root

    implicitWidth: 472
    implicitHeight: 171
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string deviceName: "No Devices Available"
    property string statusText: "Status Text - \nDo not localize"
    property int eraseMode: 0 // 0=Quickly, 1=Completely
    property bool canEject: false
    property bool canErase: false

    signal ejectClicked()
    signal cancelClicked()
    signal eraseClicked()

    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#6e6d6d" : "#bcbcbc"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    // Hand-drawn optical erase emblem (56×56 at 23.5, 19)
    Canvas {
        x: 23.5; y: 19; width: 56; height: 56
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            var cx = 28, cy = 28, r = 27
            ctx.save()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.clip()
            var bg = ctx.createRadialGradient(cx, cy - 8, 4, cx, cy, r)
            bg.addColorStop(0, "#464646"); bg.addColorStop(1, "#141414")
            ctx.fillStyle = bg; ctx.fillRect(0, 0, 56, 56)
            var tg = ctx.createLinearGradient(0, 2, 0, 54)
            tg.addColorStop(0, "#3cf6d0"); tg.addColorStop(1, "#5bf0e4")
            ctx.fillStyle = tg
            for (var i = 0; i < 2; i++) {
                ctx.save(); ctx.translate(cx, cy); ctx.rotate(i * Math.PI)
                ctx.beginPath()
                ctx.moveTo(0, 0)
                ctx.bezierCurveTo(6, -12, 20, -14, 24, -2)
                ctx.arc(0, 0, r, -0.1, -Math.PI * 0.72, true)
                ctx.bezierCurveTo(-8, -8, -4, -3, 0, 0)
                ctx.closePath(); ctx.fill()
                ctx.restore()
            }
            var gloss = ctx.createLinearGradient(0, 1, 0, 24)
            gloss.addColorStop(0, "rgba(255,255,255,0.48)"); gloss.addColorStop(1, "rgba(255,255,255,0.0)")
            ctx.fillStyle = gloss; ctx.beginPath(); ctx.ellipse(cx - 19, 3, 38, 18, 0, 0, Math.PI * 2); ctx.fill()
            ctx.restore()
        }
    }

    Text {
        x: 97; y: 16; width: 86.5; height: 16
        text: "Erase Disc In:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 198; y: 18; width: 245; height: 16
        text: root.deviceName; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 107; y: 48; width: 342; height: 28
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        lineHeight: 1.2
    }

    Text {
        x: 99; y: 94; width: 120; height: 16
        text: "Erase data on disc:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 1: Quickly (222.5,94)
    Item {
        x: 222.5; y: 94; width: 80; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.eraseMode === 0 ? root.chkOn : root.chkOff
            Rectangle { visible: root.eraseMode === 0; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Quickly"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseMode = 0 }
    }

    // Radio 2: Completely (317.5,94)
    Item {
        x: 317.5; y: 94; width: 100; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.eraseMode === 1 ? root.chkOn : root.chkOff
            Rectangle { visible: root.eraseMode === 1; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Completely"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseMode = 1 }
    }

    Rectangle {
        x: 99; y: 130; width: 70; height: 24; radius: 7
        color: root.canEject ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Eject"; color: root.canEject ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canEject; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ejectClicked() }
    }
    Rectangle {
        x: 308; y: 127; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 386; y: 127; width: 66; height: 24; radius: 7; color: root.canErase ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Erase"; color: root.canErase ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canErase; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseClicked() }
    }
}
