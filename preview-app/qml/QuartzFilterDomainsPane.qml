import QtQuick
import Ambrosia

// Quartz Filter Domains pane, pixel-matched to macOS 26
// QuartzFilters.framework ComponentDomains.nib (520×72 pt).
Rectangle {
    id: root

    implicitWidth: 520
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool applicationsDomain: true
    property bool pdfWorkflowsDomain: true
    property bool printingDomain: true

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color chkOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: Theme.dark ? "#e5e5e5" : "#222222"

    Repeater {
        model: [
            { label: "Applications", y: 6, checked: root.applicationsDomain },
            { label: "PDF Workflows", y: 28, checked: root.pdfWorkflowsDomain },
            { label: "Printing", y: 50, checked: root.printingDomain }
        ]
        Item {
            x: 6; y: modelData.y; width: 130; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: modelData.checked ? root.chkOn : root.chkOff
                Canvas {
                    visible: modelData.checked; anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset()
                        ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                    }
                }
            }
            Text { x: 22; y: 0; height: 16; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        }
    }
}
