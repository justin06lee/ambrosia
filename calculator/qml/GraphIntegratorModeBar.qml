import QtQuick
import Ambrosia

// Grapher.app Integrator mode selector bar (Integrator, 367x64).
// Pixel-matched against macOS 27.3 Grapher.app (Integrator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 367
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int modeIndex: 0
    readonly property var modes: [
        "Area",
        "Area (along abscissa)",
        "Area (along ordinate)",
        "Surface (along abscissa)",
        "Surface (along ordinate)",
        "Length"
    ]

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 20.5
        y: 24
        text: "Integrate:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelText
    }

    // PopUpButton (86.5, 20, 197.5x24)
    Rectangle {
        x: 86.5
        y: 20
        width: 197.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.modes[root.modeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            x: 177.5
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
            onClicked: root.modeIndex = (root.modeIndex + 1) % root.modes.length
        }
    }
}
