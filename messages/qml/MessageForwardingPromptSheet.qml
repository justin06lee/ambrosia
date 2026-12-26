import QtQuick
import Ambrosia

// Messages Text Message Forwarding prompt sheet (SMSRelayViewController, 273x249).
// Pixel-matched against macOS 27.3 FaceTime RemotePeoplePicker (SMSRelayViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 273
    implicitHeight: 249
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal cancelled()
    signal turnOnClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color iconColor: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    // Dual speech-bubble icon (111..162, 29.5..71)
    Canvas {
        id: bubbles
        x: 106
        y: 25.5
        width: 62
        height: 52
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();

            function roundRectPath(x, y, w, h, r) {
                ctx.beginPath();
                ctx.moveTo(x + r, y);
                ctx.lineTo(x + w - r, y);
                ctx.quadraticCurveTo(x + w, y, x + w, y + r);
                ctx.lineTo(x + w, y + h - r);
                ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
                ctx.lineTo(x + r, y + h);
                ctx.quadraticCurveTo(x, y + h, x, y + h - r);
                ctx.lineTo(x, y + r);
                ctx.quadraticCurveTo(x, y, x + r, y);
                ctx.closePath();
            }

            // Back speech bubble (local x=5..44, y=4.5..34.5) + bottom-left tail
            ctx.fillStyle = root.iconColor;
            roundRectPath(5, 4.5, 39.5, 30, 7.5);
            ctx.fill();
            ctx.beginPath();
            ctx.moveTo(13.5, 33);
            ctx.lineTo(13.5, 40.5);
            ctx.quadraticCurveTo(13.5, 41.8, 15.2, 40.6);
            ctx.lineTo(22.5, 33);
            ctx.closePath();
            ctx.fill();

            // Cutout border around front bubble
            ctx.fillStyle = root.bgColor;
            roundRectPath(21.5, 11, 36.5, 29.5, 9);
            ctx.fill();

            // Front speech bubble (local x=23.5..56, y=13.5..38.5) + bottom-right tail
            ctx.fillStyle = root.iconColor;
            roundRectPath(23.5, 13.5, 32.5, 25, 7);
            ctx.fill();
            ctx.beginPath();
            ctx.moveTo(47.5, 37);
            ctx.lineTo(47.5, 45);
            ctx.quadraticCurveTo(47.5, 46.2, 46.0, 45.2);
            ctx.lineTo(39.0, 37);
            ctx.closePath();
            ctx.fill();
        }
        Connections {
            target: root
            function onDarkChanged() { bubbles.requestPaint(); }
        }
    }

    Text {
        x: 65.5
        y: 94.5
        width: 142.5
        horizontalAlignment: Text.AlignHCenter
        text: "Message Forwarding"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Text {
        x: 18
        y: 124.5
        width: 237
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "Turn on Text Message Forwarding to be\nable to invite all participants."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    // Large pill Cancel / Turn On buttons (sz=3, h=28, radius=14)
    Rectangle {
        x: 20
        y: 198.5
        width: 112.5
        height: 28
        radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 140.5
        y: 198.5
        width: 112.5
        height: 28
        radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Turn On"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.turnOnClicked() }
    }
}
