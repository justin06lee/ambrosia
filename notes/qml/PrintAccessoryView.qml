import QtQuick
import Ambrosia

// Notes Print Panel accessory view (406x49 pt, measured offscreen from
// macOS 27.3 Notes.app ICMPrintPanelAccessoryController.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool hosted: false
    property bool printHeaderFooter: true
    property bool showRewrap: true
    property bool rewrapToFit: true
    property bool activeControls: true

    signal printHeaderFooterRequested(bool checked)
    signal rewrapToFitRequested(bool checked)

    implicitWidth: 406
    implicitHeight: 49
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e3e3e3" : "#343434"
    readonly property color chkOn: activeControls ? (Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg) : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 220; height: 16
        Rectangle {
            anchors.left: parent.left
            width: 16; height: 16; radius: 4.5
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
            anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
            text: cr.label
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        CheckRow {
            objectName: "notesPrintHeaderFooterCheck"
            anchors.left: parent.left; anchors.leftMargin: 108.5; y: 5
            checked: root.printHeaderFooter
            label: qsTr("Print header and footer")
            onToggled: {
                const next = !root.printHeaderFooter;
                if (!root.hosted)
                    root.printHeaderFooter = next;
                root.printHeaderFooterRequested(next);
            }
        }

        CheckRow {
            objectName: "notesPrintRewrapCheck"
            visible: root.showRewrap
            anchors.left: parent.left; anchors.leftMargin: 108.5; y: 27
            checked: root.rewrapToFit
            label: qsTr("Rewrap contents to fit page")
            onToggled: {
                const next = !root.rewrapToFit;
                if (!root.hosted)
                    root.rewrapToFit = next;
                root.rewrapToFitRequested(next);
            }
        }
    }
}
