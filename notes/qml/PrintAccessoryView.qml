import QtQuick
import Ambrosia

// Notes Print Panel accessory view (406x49 pt, measured offscreen from
// macOS 26 Notes.app ICMPrintPanelAccessoryController.nib).
Item {
    id: root

    property bool dark: false
    property bool printHeaderFooter: false
    property bool showRewrap: false
    property bool rewrapToFit: false
    property bool activeControls: false

    implicitWidth: 406
    implicitHeight: 49

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color chkOn: activeControls ? (dark ? "#067eff" : "#0078f9") : (dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color chkOff: dark ? "#343434" : "#d5d5d5"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e1e1e1" : "#1f1f1f")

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
                    var c = getContext("2d"); c.clearRect(0, 0, width, height);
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
