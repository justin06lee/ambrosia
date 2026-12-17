import QtQuick
import Ambrosia

// Quartz Filter PDF/X-3 Options pane, pixel-matched to macOS 26
// QuartzFilters.framework ComponentPDFX3Options.nib (520×308 pt).
Rectangle {
    id: root

    implicitWidth: 520
    implicitHeight: 308
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string destinationProfile: "Profile 1"
    property bool addTrimbox: false
    property bool addBleedbox: false
    property bool flattenTransparency: false
    property bool trapped: false

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color chkOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: Theme.dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    // Top 3 text field rows
    Repeater {
        model: [
            { label: "Output Condition Identifier:", ly: 10, fy: 5 },
            { label: "Output Condition:", ly: 44, fy: 39 },
            { label: "Info:", ly: 78, fy: 73 },
            { label: "Registry Name:", ly: 154, fy: 149 }
        ]
        Item {
            Text {
                x: 34; y: modelData.ly; width: 167.5; height: 16
                text: modelData.label; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                x: 208.5; y: modelData.fy; width: 292.5; height: 26; radius: 7
                color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
            }
        }
    }

    // Destination Profile popup row (y=118)
    Text {
        x: 34; y: 122; width: 167.5; height: 16
        text: "Destination Profile:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 209.5; y: 118; width: 290.5; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.destinationProfile; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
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

    // Bottom 4 checkboxes
    Repeater {
        model: [
            { label: "Add Trimbox if needed", y: 190 },
            { label: "Add Bleedbox if needed", y: 222 },
            { label: "Flatten Transparency", y: 254 },
            { label: "Trapped", y: 286 }
        ]
        Item {
            x: 6; y: modelData.y; width: 196; height: 16
            Rectangle { x: 0; y: 0; width: 16; height: 16; radius: 4.5; color: root.chkOff }
            Text { x: 22; y: 0; height: 16; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        }
    }

    // Trimbox 4 fields (y=185) + Bleedbox 4 fields (y=217) + Transparency 2 fields (y=249)
    Repeater {
        model: [
            { x: 208.5, y: 185 }, { x: 266.5, y: 185 }, { x: 324.5, y: 185 }, { x: 382.5, y: 185 },
            { x: 208.5, y: 217 }, { x: 266.5, y: 217 }, { x: 324.5, y: 217 }, { x: 382.5, y: 217 },
            { x: 208.5, y: 249 }, { x: 266.5, y: 249 }
        ]
        Rectangle {
            x: modelData.x; y: modelData.y; width: 52; height: 26; radius: 7
            color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        }
    }
}
