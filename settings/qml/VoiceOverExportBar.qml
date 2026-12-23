import QtQuick
import Ambrosia

// VoiceOver Utility Export Preferences save-panel accessory bar (ExportViewController, 440x30).
// Pixel-matched against macOS 27.3 VoiceOver Utility.app (ExportViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 440
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int scopeIndex: 1
    readonly property var scopes: ["All", "Numpad Commander Key Assignments", "Keyboard Commander Key Assignments"]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 23
        y: 6.5
        width: 47.5
        horizontalAlignment: Text.AlignRight
        text: "Export:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // PopUpButton (76.5, 2.5, 283.5x24)
    Rectangle {
        x: 76.5
        y: 2.5
        width: 283.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.scopes[root.scopeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: expChev
            x: 264.5
            y: 5
            width: 14
            height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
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
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.scopeIndex = (root.scopeIndex + 1) % root.scopes.length
        }
    }
}
