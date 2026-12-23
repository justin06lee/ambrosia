import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 DeauthorizationKit.framework DKConfirmationWindowController.nib (480x106).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "<< from Localizable.strings >>"
    property string bodyText: "<< from Localizable.strings >>"

    signal cancelClicked()
    signal eraseClicked()

    implicitWidth: 480
    implicitHeight: 106

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Original Ambrosia 32x32 golden warning triangle (36, 36)
    Canvas {
        id: warnIcon
        x: 36; y: 36; width: 32; height: 32
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            // Outer white rim
            ctx.fillStyle = "#f2f2f2";
            ctx.beginPath();
            ctx.moveTo(16.0, 2.0);
            ctx.quadraticCurveTo(17.8, 2.0, 18.8, 3.8);
            ctx.lineTo(30.2, 25.0);
            ctx.quadraticCurveTo(31.2, 27.6, 28.4, 28.0);
            ctx.lineTo(3.6, 28.0);
            ctx.quadraticCurveTo(0.8, 27.6, 1.8, 25.0);
            ctx.lineTo(13.2, 3.8);
            ctx.quadraticCurveTo(14.2, 2.0, 16.0, 2.0);
            ctx.closePath();
            ctx.fill();
            // Inner gold gradient triangle
            var g = ctx.createLinearGradient(0, 4, 0, 27);
            g.addColorStop(0.0, "#ffdc2e");
            g.addColorStop(1.0, "#e2a700");
            ctx.fillStyle = g;
            ctx.beginPath();
            ctx.moveTo(16.0, 4.2);
            ctx.quadraticCurveTo(17.2, 4.2, 17.9, 5.5);
            ctx.lineTo(28.0, 24.4);
            ctx.quadraticCurveTo(28.6, 26.0, 26.8, 26.2);
            ctx.lineTo(5.2, 26.2);
            ctx.quadraticCurveTo(3.4, 26.0, 4.0, 24.4);
            ctx.lineTo(14.1, 5.5);
            ctx.quadraticCurveTo(14.8, 4.2, 16.0, 4.2);
            ctx.closePath();
            ctx.fill();
            // White exclamation mark
            ctx.fillStyle = "#ffffff";
            ctx.beginPath();
            ctx.roundedRect(14.6, 10.2, 2.8, 9.2, 1.4, 1.4);
            ctx.fill();
            ctx.beginPath();
            ctx.arc(16.0, 22.4, 1.6, 0, Math.PI * 2);
            ctx.fill();
        }
        Connections { target: root; function onDarkChanged() { warnIcon.requestPaint(); } }
    }

    Item {
        x: 92; y: 20; width: 368; height: 12; clip: true
        Text {
            x: 0; y: -1; width: parent.width; height: 16
            text: root.headingText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            color: root.ink
        }
    }

    Text {
        x: 92; y: 40; width: 368; height: 14
        text: root.bodyText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 316; y: 62; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 394; y: 62; width: 66; height: 24; radius: 6
        color: eraMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Erase"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: eraMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eraseClicked() }
    }
}
