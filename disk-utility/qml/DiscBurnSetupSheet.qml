import QtQuick
import Ambrosia

// Disc Burn Setup sheet, pixel-matched to macOS 27.3
// DiscRecordingUI.framework BurnSetup.nib (500×340 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 340
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string deviceName: "No Devices Available"
    property string statusText: "Status Text - \nDo not localize"
    property string burnSpeed: "40x"
    property bool eraseBeforeBurning: true
    property bool leaveAppendable: false
    property bool verifyBurnedData: true
    property int afterBurning: 0 // 0=Eject disc, 1=Mount on Desktop
    property bool canEject: false
    property bool canBurn: false

    signal ejectClicked()
    signal cancelClicked()
    signal burnClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color chkGlyph: dark ? "#e5e5e5" : "#262626"
    readonly property color radioDot: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"

    // Hand-drawn optical burn emblem (56×56 at 23.5, 19)
    Canvas {
        x: 23.5; y: 19; width: 56; height: 56
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var cx = 28, cy = 28, r = 27
            ctx.save()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.clip()
            var bg = ctx.createRadialGradient(cx, cy - 10, 4, cx, cy, r)
            bg.addColorStop(0, "#464646"); bg.addColorStop(1, "#141414")
            ctx.fillStyle = bg; ctx.fillRect(0, 0, 56, 56)
            var wg = ctx.createLinearGradient(0, 2, 0, 54)
            wg.addColorStop(0, "#ffd85a"); wg.addColorStop(0.55, "#fff466"); wg.addColorStop(1, "#e8d238")
            ctx.fillStyle = wg
            for (var i = 0; i < 3; i++) {
                var a0 = -Math.PI / 2 - Math.PI / 6 + i * (2 * Math.PI / 3)
                ctx.beginPath(); ctx.moveTo(cx, cy); ctx.arc(cx, cy, r, a0, a0 + Math.PI / 3); ctx.closePath(); ctx.fill()
            }
            var gloss = ctx.createLinearGradient(0, 1, 0, 26)
            gloss.addColorStop(0, "rgba(255,255,255,0.52)"); gloss.addColorStop(1, "rgba(255,255,255,0.0)")
            ctx.fillStyle = gloss; ctx.beginPath(); ctx.ellipse(cx - 20, 3, 40, 20); ctx.fill()
            ctx.restore()
        }
    }

    // Burn Disc In label (101,16.5 78.5×16 right-aligned)
    Text {
        x: 101; y: 16.5; width: 78.5; height: 16
        text: "Burn Disc In:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 195; y: 18.5; width: 245; height: 16
        text: root.deviceName; color: root.cbInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Disclosure button (453,15 24×24 radius 7)
    Rectangle {
        x: 453; y: 15; width: 24; height: 24; radius: 7; color: root.ctrlFill
        Canvas {
            id: burnDisclChev
            anchors.centerIn: parent; width: 14; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.5, 5.0); ctx.lineTo(7, 9.5); ctx.lineTo(11.5, 5.0); ctx.stroke()
            }
        }
    }

    // Status text (108,49 375×28)
    Text {
        x: 108; y: 49; width: 375; height: 28
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    // Burn Options section header + separator (103,94.5 + 193,101 289×1)
    Text {
        x: 103; y: 94.5; width: 90; height: 16
        text: "Burn Options"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 193; y: 101; width: 289; height: 1; color: root.sepColor }

    // Speed row
    Text {
        x: 113; y: 122; width: 46.5; height: 16
        text: "Speed:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 165.5; y: 118; width: 145; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.burnSpeed; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Canvas {
            id: speedChev
            x: parent.width - 19.5; y: 6.5; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Erase disc before burning (115,150)
    Item {
        x: 115; y: 150; width: 190; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.eraseBeforeBurning ? root.chkOn : root.chkOff
            Canvas {
                visible: root.eraseBeforeBurning; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Erase disc before burning"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseBeforeBurning = !root.eraseBeforeBurning }
    }

    // Leave disc appendable (115,172)
    Item {
        x: 115; y: 172; width: 175; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.leaveAppendable ? root.chkOn : root.chkOff
            Canvas {
                visible: root.leaveAppendable; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Leave disc appendable"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.leaveAppendable = !root.leaveAppendable }
    }

    // After Burning section header + separator (103,204.5 + 193.5,211 288.5×1)
    Text {
        x: 103; y: 204.5; width: 90; height: 16
        text: "After Burning"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 193.5; y: 211; width: 288.5; height: 1; color: root.sepColor }

    // Verify burned data (115,228)
    Item {
        x: 115; y: 228; width: 150; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.verifyBurnedData ? root.chkOn : root.chkOff
            Canvas {
                visible: root.verifyBurnedData; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Verify burned data"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.verifyBurnedData = !root.verifyBurnedData }
    }

    // Radio 1: Eject disc (115,252)
    Item {
        x: 115; y: 252; width: 110; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.afterBurning === 0 ? root.chkOn : root.chkOff
            Rectangle { visible: root.afterBurning === 0; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Eject disc"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.afterBurning = 0 }
    }

    // Radio 2: Mount on Desktop (252.5,252)
    Item {
        x: 252.5; y: 252; width: 145; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.afterBurning === 1 ? root.chkOn : root.chkOff
            Rectangle { visible: root.afterBurning === 1; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Mount on Desktop"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.afterBurning = 1 }
    }

    // Full-width bottom separator (0,282.5 500×1)
    Rectangle { x: 0; y: 282.5; width: 500; height: 1; color: root.sepColor }

    // Bottom buttons: Eject (disabled), Cancel, Burn
    Rectangle {
        x: 103; y: 304; width: 70; height: 24; radius: 7
        color: root.canEject ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Eject"; color: root.canEject ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canEject; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ejectClicked() }
    }
    Rectangle {
        x: 336; y: 304; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 414; y: 304; width: 66; height: 24; radius: 7; color: root.canBurn ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Burn"; color: root.canBurn ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canBurn; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.burnClicked() }
    }
}
