import QtQuick
import Ambrosia

// Quartz Filter Image Sampling pane, pixel-matched to macOS 27.3
// QuartzFilters.framework ComponentImageSampling.nib (520×161 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 520
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string quality: "Low"
    property bool setScale: true
    property bool setResolution: true
    property bool constrainSize: true

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 178.5; y: 14.5; width: 48.5; height: 16
        text: "Quality:"; color: root.primaryInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 235; y: 10; width: 96; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: root.quality; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property color ink: root.labelInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Set Scale row
    Item {
        x: 148; y: 50; width: 82; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.setScale ? root.chkOn : root.chkOff
            Canvas {
                visible: root.setScale; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0.5; height: 16; text: "Set Scale"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setScale = !root.setScale }
    }
    Rectangle { x: 234; y: 45; width: 52; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder }
    Text { x: 293; y: 50.5; height: 16; text: "%"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Set Resolution row
    Item {
        x: 117.5; y: 84; width: 112; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.setResolution ? root.chkOn : root.chkOff
            Canvas {
                visible: root.setResolution; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0.5; height: 16; text: "Set Resolution"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setResolution = !root.setResolution }
    }
    Rectangle { x: 234; y: 79; width: 52; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder }
    Text { x: 293; y: 84.5; height: 16; text: "Pixels / Inch"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    // Constrain Size row
    Item {
        x: 117.5; y: 116; width: 112; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.constrainSize ? root.chkOn : root.chkOff
            Canvas {
                visible: root.constrainSize; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0.5; height: 16; text: "Constrain Size"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.constrainSize = !root.constrainSize }
    }
    Rectangle { x: 234; y: 111; width: 52; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder }
    Text { x: 235; y: 140; width: 50; height: 11; text: "Min"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 9 }) }
    Rectangle { x: 292; y: 111; width: 52; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder }
    Text { x: 293; y: 140; width: 50; height: 11; text: "Max"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 9 }) }
    Text { x: 351; y: 116.5; height: 16; text: "Pixels"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
}
