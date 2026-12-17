import QtQuick
import Ambrosia

// Quartz Filter PDF Policies pane, pixel-matched to macOS 26
// QuartzFilters.framework ComponentPDFPolicies.nib (520×72 pt).
Rectangle {
    id: root

    implicitWidth: 520
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool dontManageSpotColors: true
    property string policyMode: "Don't Change"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color chkOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: Theme.dark ? "#e5e5e5" : "#222222"

    Item {
        x: 6; y: 6; width: 290; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.dontManageSpotColors ? root.chkOn : root.chkOff
            Canvas {
                visible: root.dontManageSpotColors; anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Don't Manage Spot Colors and Separations"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.dontManageSpotColors = !root.dontManageSpotColors }
    }

    Rectangle {
        x: 6; y: 42; width: 138; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.policyMode; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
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
}
