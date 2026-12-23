import QtQuick
import Ambrosia

// Audio/AVB Entity Search progress sheet (AACEntitySearchWindowController-win-480x137, 480x137pt).
// Measured against macOS 27.3 Golden Gate AVB Configuration AACEntitySearchWindowController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 137
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string heading: ""
    property string statusText: ""
    property real progress: 0.0

    signal cancelled()
    signal searchAgain()
    signal continued()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color capFill: "#aaaaaa"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#464646" : "#e0e0e0"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        height: 16
        visible: text.length > 0
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Canvas {
        id: searchProgCanvas
        x: 20
        y: 49
        width: 440
        height: 8
        property color fillCol: root.trackFill
        property color borderCol: root.trackBorder
        property color barCol: root.capFill
        property real val: root.progress
        onFillColChanged: requestPaint()
        onBorderColChanged: requestPaint()
        onBarColChanged: requestPaint()
        onValChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var r = 4.0;
            ctx.fillStyle = borderCol;
            ctx.beginPath();
            ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5);
            ctx.arc(width - r, r, r, -Math.PI / 2, Math.PI / 2);
            ctx.closePath();
            ctx.fill();

            var ir = 3.5;
            ctx.fillStyle = fillCol;
            ctx.beginPath();
            ctx.arc(r, r, ir, Math.PI / 2, Math.PI * 1.5);
            ctx.arc(width - r, r, ir, -Math.PI / 2, Math.PI / 2);
            ctx.closePath();
            ctx.fill();

            ctx.save();
            ctx.beginPath();
            ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5);
            ctx.arc(width - r, r, r, -Math.PI / 2, Math.PI / 2);
            ctx.closePath();
            ctx.clip();
            var fillW = Math.max(4.0, Math.min(width, width * val));
            ctx.fillStyle = barCol;
            ctx.beginPath();
            if (fillW <= 4.5) {
                ctx.ellipse(0.0, 0.4, 4.0, 7.2);
            } else {
                ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5);
                ctx.arc(fillW - r, r, r, -Math.PI / 2, Math.PI / 2);
                ctx.closePath();
            }
            ctx.fill();
            ctx.restore();
        }
    }

    Text {
        x: 20
        y: 70
        height: 16
        visible: text.length > 0
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    component SearchBtn: Rectangle {
        id: sb
        property string label: ""
        signal clicked()
        y: 93
        height: 24
        radius: 7
        color: sbMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: sb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: sbMa
            anchors.fill: parent
            onClicked: sb.clicked()
        }
    }

    SearchBtn { x: 189; width: 66; label: "Cancel"; onClicked: root.cancelled() }
    SearchBtn { x: 267; width: 102.5; label: "Search again"; onClicked: root.searchAgain() }
    SearchBtn { x: 381.5; width: 78.5; label: "Continue"; onClicked: root.continued() }
}
