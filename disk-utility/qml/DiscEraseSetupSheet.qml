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

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color radioDot: dark ? "#e5e5e5" : "#262626"

    // Hand-drawn optical erase emblem (56×56 at 23.5, 19)
    Canvas {
        x: 23.5; y: 19; width: 56; height: 56
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var cx = 28, cy = 28, r = 27
            ctx.save()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.clip()
            var bg = ctx.createRadialGradient(cx, cy - 6, 3, cx, cy, r)
            bg.addColorStop(0, "#4c4c4c"); bg.addColorStop(0.7, "#242424"); bg.addColorStop(1, "#121212")
            ctx.fillStyle = bg; ctx.fillRect(0, 0, 56, 56)
            // Original 2-arm spiral swirl
            var tg = ctx.createRadialGradient(cx, cy - 6, 2, cx, cy, r)
            tg.addColorStop(0, "#8bf7ef"); tg.addColorStop(0.55, "#42f0d4"); tg.addColorStop(1, "#1fd4b8")
            ctx.strokeStyle = tg; ctx.lineCap = "round"
            for (var i = 0; i < 2; i++) {
                ctx.save(); ctx.translate(cx, cy); ctx.rotate(i * Math.PI - 0.5)
                ctx.beginPath()
                for (var t = 0; t <= 40; t++) {
                    var u = t / 40.0
                    var rad = 3.5 + u * 23.5
                    var ang = u * Math.PI * 1.15
                    var px = Math.cos(ang) * rad
                    var py = Math.sin(ang) * rad
                    if (t === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py)
                }
                ctx.lineWidth = 8.5
                ctx.stroke()
                ctx.restore()
            }
            var gloss = ctx.createLinearGradient(0, 1, 0, 24)
            gloss.addColorStop(0, "rgba(255,255,255,0.50)"); gloss.addColorStop(1, "rgba(255,255,255,0.0)")
            ctx.fillStyle = gloss; ctx.beginPath(); ctx.ellipse(cx - 19, 3, 38, 18); ctx.fill()
            ctx.restore()
            ctx.strokeStyle = "rgba(0,0,0,0.35)"; ctx.lineWidth = 1.0
            ctx.beginPath(); ctx.arc(cx, cy, r - 0.5, 0, Math.PI * 2); ctx.stroke()
        }
    }

    Text {
        x: 97; y: 16.5; width: 83; height: 16
        text: "Erase Disc In:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 198.5; y: 18.5; width: 245; height: 16
        text: root.deviceName; color: root.cbInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 107; y: 48; width: 342; height: 28
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    Text {
        x: 99; y: 94; width: 120; height: 16
        text: "Erase data on disc:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 1: Quickly (222.5,94)
    Item {
        x: 222.5; y: 94; width: 80; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.eraseMode === 0 ? root.chkOn : root.chkOff
            Rectangle { visible: root.eraseMode === 0; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Quickly"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseMode = 0 }
    }

    // Radio 2: Completely (317.5,94)
    Item {
        x: 317.5; y: 94; width: 100; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.eraseMode === 1 ? root.chkOn : root.chkOff
            Rectangle { visible: root.eraseMode === 1; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Completely"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseMode = 1 }
    }

    Rectangle {
        x: 99; y: 130; width: 70; height: 24; radius: 7
        color: root.canEject ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Eject"; color: root.canEject ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canEject; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ejectClicked() }
    }
    Rectangle {
        x: 308; y: 127; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 386; y: 127; width: 66; height: 24; radius: 7; color: root.canErase ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Erase"; color: root.canErase ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canErase; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseClicked() }
    }
}
