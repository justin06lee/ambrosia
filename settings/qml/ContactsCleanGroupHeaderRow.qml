import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string groupTitle: "Table View Cell"

    signal addClicked()

    implicitWidth: 552
    implicitHeight: 12
    width: implicitWidth
    height: implicitHeight
    clip: true

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color labelColor: root.dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 0
        y: 0
        width: root.width - 28
        text: root.groupTitle
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        elide: Text.ElideRight
    }

    Item {
        x: root.width - 22
        y: -2.5
        width: 14
        height: 13

        Canvas {
            anchors.fill: parent
            property color ink: root.labelColor
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                var cx = 6.2;
                var cy = 6.5;
                ctx.beginPath();
                ctx.moveTo(cx - 4.4, cy);
                ctx.lineTo(cx + 4.4, cy);
                ctx.moveTo(cx, cy - 4.4);
                ctx.lineTo(cx, cy + 4.4);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addClicked()
        }
    }
}
