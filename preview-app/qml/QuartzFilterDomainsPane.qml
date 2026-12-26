import QtQuick
import Ambrosia

// Quartz Filter Domains pane, pixel-matched to macOS 27.3
// QuartzFilters.framework ComponentDomains.nib (520×72 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 520
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool applicationsDomain: true
    property bool pdfWorkflowsDomain: true
    property bool printingDomain: true

    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color chkGlyph: dark ? "#e5e5e5" : "#262626"

    component DomCheck: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        x: 6; width: 130; height: 16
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
        Text { x: 22; y: 0.5; height: 16; text: parent.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    DomCheck { y: 6; label: "Applications"; checked: root.applicationsDomain; onToggled: root.applicationsDomain = !root.applicationsDomain }
    DomCheck { y: 28; label: "PDF Workflows"; checked: root.pdfWorkflowsDomain; onToggled: root.pdfWorkflowsDomain = !root.pdfWorkflowsDomain }
    DomCheck { y: 50; label: "Printing"; checked: root.printingDomain; onToggled: root.printingDomain = !root.printingDomain }
}
