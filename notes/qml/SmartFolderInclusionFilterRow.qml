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
    color: Theme.dark ? "#242222" : "#ffffff"
    clip: true

    property string selectedOption: "Include"

    signal optionClicked()

    readonly property color popFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: Theme.dark ? "#e5e5e5" : "#303030"

    Rectangle {
        x: 0; y: 0; width: 95; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 10; width: parent.width - 30; height: parent.height
            text: root.selectedOption
            color: root.popInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d");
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
