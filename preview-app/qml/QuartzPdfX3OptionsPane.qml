import QtQuick
import Ambrosia

// Quartz Filter PDF/X-3 Options pane, pixel-matched to macOS 27.3
// QuartzFilters.framework ComponentPDFX3Options.nib (520×308 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 520
    implicitHeight: 308
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string destinationProfile: "Profile 1"
    property bool addTrimbox: true
    property bool addBleedbox: true
    property bool flattenTransparency: true
    property bool trapped: true

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component X3Check: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        x: 6; width: 196; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.chkOn : root.chkOff
            Canvas {
                visible: parent.parent.checked; anchors.fill: parent
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0.5; height: 16; text: parent.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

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
                x: 34; y: modelData.ly + 0.5; width: 167.5; height: 16
                text: modelData.label; color: root.primaryInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.2
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 13 })
            }
            Rectangle {
                x: 208.5; y: modelData.fy; width: 292.5; height: 26; radius: 7
                color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
            }
        }
    }

    // Destination Profile popup row (y=118)
    Text {
        x: 34; y: 122.5; width: 167.5; height: 16
        text: "Destination Profile:"; color: root.primaryInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.2
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 209.5; y: 118; width: 290.5; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: root.destinationProfile; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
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

    // Bottom 4 checkboxes
    X3Check { y: 190; label: "Add Trimbox if needed"; checked: root.addTrimbox; onToggled: root.addTrimbox = !root.addTrimbox }
    X3Check { y: 222; label: "Add Bleedbox if needed"; checked: root.addBleedbox; onToggled: root.addBleedbox = !root.addBleedbox }
    X3Check { y: 254; label: "Flatten Transparency"; checked: root.flattenTransparency; onToggled: root.flattenTransparency = !root.flattenTransparency }
    X3Check { y: 286; label: "Trapped"; checked: root.trapped; onToggled: root.trapped = !root.trapped }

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
