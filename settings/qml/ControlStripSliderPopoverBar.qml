import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property real value: 0.5

    signal dismissed()

    implicitWidth: 1085
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color circleColor: root.dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color circleHover: root.dark ? "#b0afaf" : "#6c6c6c"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Item {
        id: closeBtn
        x: 966
        y: 4
        width: 22
        height: 22

        Canvas {
            id: closeCanvas
            anchors.fill: parent
            property color fillCol: closeMouse.containsMouse ? root.circleHover : root.circleColor
            property color crossCol: root.groundColor
            onFillColChanged: requestPaint()
            onCrossColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.fillStyle = fillCol;
                ctx.beginPath();
                ctx.arc(width / 2, height / 2, 10.5, 0, Math.PI * 2);
                ctx.fill();

                ctx.strokeStyle = crossCol;
                ctx.lineWidth = 2.1;
                ctx.lineCap = "round";
                var r = 3.9;
                ctx.beginPath();
                ctx.moveTo(width / 2 - r, height / 2 - r);
                ctx.lineTo(width / 2 + r, height / 2 + r);
                ctx.moveTo(width / 2 + r, height / 2 - r);
                ctx.lineTo(width / 2 - r, height / 2 + r);
                ctx.stroke();
            }
        }

        MouseArea {
            id: closeMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismissed()
        }
    }
}
