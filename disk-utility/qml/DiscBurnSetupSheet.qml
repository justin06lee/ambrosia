import QtQuick
import Ambrosia

// Disc Burn Setup sheet, pixel-matched to macOS 26
// DiscRecordingUI.framework BurnSetup.nib (503×340 pt).
Rectangle {
    id: root

    implicitWidth: 503
    implicitHeight: 340
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusText: "Status Text - \nDo not localize"
    property string burnSpeed: "40x"
    property bool eraseBeforeBurning: true
    property bool leaveAppendable: false
    property bool verifyBurnedData: true
    property int afterBurning: 0 // 0=Eject disc, 1=Mount on Desktop
    property bool canEject: false

    signal ejectClicked()
    signal cancelClicked()
    signal burnClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color chkOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: Theme.dark ? "#e5e5e5" : "#222222"
    readonly property color radioDot: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"

    // Burn Disc In label (101,16 81×16 right-aligned)
    Text {
        x: 101; y: 16; width: 81; height: 16
        text: "Burn Disc In:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // Disclosure button (456,15 24×24 radius 6)
    Rectangle {
        x: 456; y: 15; width: 24; height: 24; radius: 6; color: root.ctrlFill
        Canvas {
            anchors.centerIn: parent; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.5, 4.5); ctx.lineTo(7, 9.5); ctx.lineTo(11.5, 4.5); ctx.stroke()
            }
        }
    }

    // Status text (106,49 379×28)
    Text {
        x: 108; y: 49; width: 375; height: 28
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        lineHeight: 1.2
    }

    // Burn Options section header + separator (101,94 + 193,101 292×1)
    Text {
        x: 103; y: 94; width: 90; height: 16
        text: "Burn Options"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 193; y: 101; width: 292; height: 1; color: root.sepColor }

    // Speed row
    Text {
        x: 113; y: 122; width: 46.5; height: 16
        text: "Speed:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 165.5; y: 118; width: 145; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.burnSpeed; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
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
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Erase disc before burning"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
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
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Leave disc appendable"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.leaveAppendable = !root.leaveAppendable }
    }

    // After Burning section header + separator (101,204 + 193.5,211 291.5×1)
    Text {
        x: 103; y: 204; width: 90; height: 16
        text: "After Burning"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 193.5; y: 211; width: 291.5; height: 1; color: root.sepColor }

    // Verify burned data (115,228)
    Item {
        x: 115; y: 228; width: 150; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.verifyBurnedData ? root.chkOn : root.chkOff
            Canvas {
                visible: root.verifyBurnedData; anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Verify burned data"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.verifyBurnedData = !root.verifyBurnedData }
    }

    // Radio 1: Eject disc (115,252)
    Item {
        x: 115; y: 252; width: 110; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.afterBurning === 0 ? root.chkOn : root.chkOff
            Rectangle { visible: root.afterBurning === 0; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Eject disc"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.afterBurning = 0 }
    }

    // Radio 2: Mount on Desktop (252.5,252)
    Item {
        x: 252.5; y: 252; width: 145; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.afterBurning === 1 ? root.chkOn : root.chkOff
            Rectangle { visible: root.afterBurning === 1; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot }
        }
        Text { x: 22; y: 0; height: 16; text: "Mount on Desktop"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.afterBurning = 1 }
    }

    // Full-width bottom separator (0,282.5 503×1)
    Rectangle { x: 0; y: 282.5; width: 503; height: 1; color: root.sepColor }

    // Bottom buttons: Eject (disabled), Cancel, Burn
    Rectangle {
        x: 103; y: 304; width: 70; height: 24; radius: 6
        color: root.canEject ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Eject"; color: root.canEject ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { enabled: root.canEject; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ejectClicked() }
    }
    Rectangle {
        x: 339; y: 304; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 417; y: 304; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Burn"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.burnClicked() }
    }
}
