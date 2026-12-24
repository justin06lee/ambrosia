import QtQuick
import Ambrosia

// Music export/save panel Format pop-up accessory view, pixel-matched to
// macOS 27.3 Music's FormatPopup.nib (250×30 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 250
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string label: "Format:"
    property string selectedFormat: ""
    property var options: []

    signal formatChanged(int index)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20; y: 5.5; width: 49; height: 17
        text: root.label
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Pop-up button (x=73, y=2.5, w=156, h=24, r=6)
    Rectangle {
        x: 73; y: 2.5; width: 156; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 8; width: parent.width - 28; height: parent.height
            text: root.selectedFormat
            visible: root.selectedFormat.length > 0
            color: root.popInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Up/down chevrons (centered around x=141..147 inside popup)
        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.2);
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.8);
                ctx.stroke();
            }
        }
    }
}
