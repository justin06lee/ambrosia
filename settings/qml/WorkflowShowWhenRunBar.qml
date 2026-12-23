import QtQuick
import Ambrosia

// Workflow Action Show When Run options bar, pixel-matched to macOS 27.3
// Automator.framework AMShowWhenRun.nib (440×56 pt).
Rectangle {
    id: root

    implicitWidth: 440
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool ignoreInput: false
    property bool showWhenRun: false
    property bool showSelectedOnly: false

    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color labelInk: dark ? "#dedddd" : "#272727"

    component OptCheck: Item {
        id: oc
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 240; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: oc.checked ? root.chkOn : root.chkOff
            Canvas {
                visible: oc.checked; anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: oc.label; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: oc.toggled() }
    }

    OptCheck { x: 10; y: 10; label: "Ignore this action's input"; checked: root.ignoreInput; onToggled: root.ignoreInput = !root.ignoreInput }
    OptCheck { x: 10; y: 32; label: "Show this action when the workflow runs"; checked: root.showWhenRun; onToggled: root.showWhenRun = !root.showWhenRun }
    OptCheck { x: 254.5; y: 32; label: "Show only the selected items"; checked: root.showSelectedOnly; onToggled: root.showSelectedOnly = !root.showSelectedOnly }
}
