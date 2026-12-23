import QtQuick
import Ambrosia

// Notes Print Panel accessory view (406x49 pt, measured offscreen from
// macOS 27.3 Notes.app ICMPrintPanelAccessoryController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool printHeaderFooter: true
    property bool showRewrap: true
    property bool rewrapToFit: true
    property bool activeControls: true

    implicitWidth: 406
    implicitHeight: 49
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color chkOn: activeControls ? (Theme.accentName === "blue" ? (dark ? "#0d7eff" : "#0078fb") : Theme.accent.bg) : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 220; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: cr.checked ? root.chkOn : root.chkOff
            Canvas {
                visible: cr.checked; anchors.fill: parent
                property color g: root.chkGlyph; onGChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                }
            }
        }
        Text {
            x: 22; y: 0
            text: cr.label
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        CheckRow {
            x: 108.5; y: 5
            checked: root.printHeaderFooter
            label: "Print header and footer"
            onToggled: root.printHeaderFooter = !root.printHeaderFooter
        }

        CheckRow {
            visible: root.showRewrap
            x: 108.5; y: 27
            checked: root.rewrapToFit
            label: "Rewrap contents to fit page"
            onToggled: root.rewrapToFit = !root.rewrapToFit
        }
    }
}
