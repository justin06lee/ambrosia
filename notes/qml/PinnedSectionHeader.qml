import QtQuick
import Ambrosia

// Notes list Pinned / collapsible section header row, pixel-matched to
// macOS 27.3 Notes' ICMNoteListPinnedNotesHeaderCellView.nib (185×22 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 185
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: "Do not localize"
    property bool expanded: true

    signal toggled()

    readonly property color titleInk: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color chevInk: dark ? "#7d7d7d" : "#808080"

    Text {
        x: 0; y: 4; width: root.width - 25; height: 14
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Canvas {
        x: root.width - 21; y: 4.5; width: 13; height: 13
        property color ink: root.chevInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            ctx.strokeStyle = ink;
            ctx.lineWidth = 1.5;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            if (root.expanded) {
                ctx.moveTo(2.5, 4.5); ctx.lineTo(6.5, 8.5); ctx.lineTo(10.5, 4.5);
            } else {
                ctx.moveTo(4.5, 2.5); ctx.lineTo(8.5, 6.5); ctx.lineTo(4.5, 10.5);
            }
            ctx.stroke();
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.expanded = !root.expanded;
                parent.requestPaint();
                root.toggled();
            }
        }
    }
}
