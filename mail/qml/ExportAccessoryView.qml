import QtQuick
import Ambrosia

// Export Mailbox file-dialog accessory, pixel-matched to macOS 27.3 Mail's
// ExportAccessoryView.nib (268×40 pt).
Rectangle {
    id: accessory

    implicitWidth: 268
    implicitHeight: 40
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool exportSubfolders: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color checkOnFill: activeControls
        ? accentBlue
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"

    width: implicitWidth
    height: implicitHeight
    color: ground

    Item {
        x: 20
        y: 12
        width: 228
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: accessory.exportSubfolders ? accessory.checkOnFill : accessory.checkOffFill

            Canvas {
                anchors.fill: parent
                visible: accessory.exportSubfolders
                property bool dark: accessory.dark
                property bool act: accessory.activeControls
                onDarkChanged: requestPaint()
                onActChanged: requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = accessory.checkGlyph;
                    c.lineWidth = 1.7;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.3);
                    c.lineTo(6.8, 11.2);
                    c.lineTo(12.0, 4.8);
                    c.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Export all subfolders"
            color: accessory.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: accessory.exportSubfolders = !accessory.exportSubfolders
        }
    }
}
