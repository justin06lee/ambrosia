import QtQuick
import Ambrosia

// Notes Smart Folder Inclusion filter row (Include / Exclude), pixel-matched to
// macOS 27.3 Notes' SmartFolderInclusionFilterView.nib (684×20 pt).
Rectangle {
    id: root

    implicitWidth: 684
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"
    clip: true

    property string selectedOption: "Include"

    signal optionClicked()

    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        x: 0; y: 0; width: 95; height: 22; radius: 6
        color: root.popFill

        Text {
            x: 12; width: parent.width - 30; height: parent.height
            text: root.selectedOption
            color: root.popInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 3; width: 14; height: 16
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.popInk;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.2);
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.8);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.optionClicked() }
    }
}
