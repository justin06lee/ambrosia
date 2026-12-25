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

    readonly property color titleInk: dark ? "#d9d9d9" : "#4e4e4e"
    readonly property color chevInk: dark ? "#808080" : "#b8b8b8"

    Text {
        x: 0; y: 4; width: root.width - 25; height: 14
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Canvas {
        x: root.width - 20; y: 6; width: 11; height: 11
        property color ink: root.chevInk
        onInkChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            ctx.strokeStyle = ink;
            ctx.lineWidth = 1.4;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            if (root.expanded) {
                ctx.moveTo(2.0, 3.8); ctx.lineTo(5.2, 7.0); ctx.lineTo(8.4, 3.8);
            } else {
                ctx.moveTo(3.8, 2.0); ctx.lineTo(7.0, 5.2); ctx.lineTo(3.8, 8.4);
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
