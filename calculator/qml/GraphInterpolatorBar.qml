import QtQuick
import Ambrosia

// Grapher.app Interpolator mode selector bar (Interpolator, 450x59).
// Pixel-matched against macOS 27.3 Grapher.app (Interpolator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 59
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property int kindIndex: 0
    readonly property var kinds: ["Affine", "Polynomial", "Exponential", "Custom"]

    signal interpolateClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color accentFill: "#017aff"

    Text {
        x: 14
        y: 20
        width: 139
        horizontalAlignment: Text.AlignRight
        text: "Kind of Interpolation:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // PopUpButton (160, 19, 165x24)
    Rectangle {
        x: 160
        y: 19
        width: 165
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.kinds[root.kindIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            x: 146
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.kindIndex = (root.kindIndex + 1) % root.kinds.length
        }
    }

    // Interpolate default button (333, 19, 97x24)
    Rectangle {
        x: 333
        y: 19
        width: 97
        height: 24
        radius: 6
        color: root.activeControls ? root.accentFill : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Interpolate"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.activeControls ? "#ffffff" : root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.interpolateClicked()
        }
    }
}
