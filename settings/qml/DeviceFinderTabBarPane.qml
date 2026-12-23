import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal overflowClicked()

    implicitWidth: 1840
    implicitHeight: 1186
    width: implicitWidth
    height: implicitHeight

    readonly property color barGround: root.dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color bodyGround: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color chevronColor: root.dark ? "#dedede" : "#262626"

    Rectangle {
        x: 0
        y: 0
        width: root.width
        height: 35
        color: root.barGround
    }

    Rectangle {
        x: 0
        y: 33.5
        width: root.width
        height: 1
        color: root.ruleColor
    }

    Rectangle {
        x: 0
        y: 35
        width: root.width
        height: root.height - 35
        color: root.bodyGround
    }

    Item {
        x: root.width - 33
        y: 9
        width: 24
        height: 16

        Canvas {
            anchors.fill: parent
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                var cy = 8.5;
                var offsets = [4.5, 9.5];
                for (var i = 0; i < offsets.length; i++) {
                    var ox = offsets[i];
                    ctx.beginPath();
                    ctx.moveTo(ox, cy - 3.8);
                    ctx.lineTo(ox + 3.8, cy);
                    ctx.lineTo(ox, cy + 3.8);
                    ctx.stroke();
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.overflowClicked()
        }
    }
}
