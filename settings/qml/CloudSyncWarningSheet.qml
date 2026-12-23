import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 DeauthorizationKit.framework DKSignOutDataSyncWindowController.nib (480x332).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "The following applications are still syncing to iCloud."
    property string bodyText: "If you don't wait until the syncing completes, you may lose data."

    signal cancelClicked()
    signal continueClicked()

    implicitWidth: 480
    implicitHeight: 332

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Original Ambrosia 64x64 golden caution triangle + 32x32 cloud badge (12, 12)
    Canvas {
        id: syncWarnIcon
        x: 12; y: 12; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            // Outer white rim triangle
            ctx.fillStyle = "#f2f2f2";
            ctx.beginPath();
            ctx.moveTo(32.0, 5.0);
            ctx.quadraticCurveTo(35.6, 5.0, 37.6, 8.6);
            ctx.lineTo(59.6, 50.0);
            ctx.quadraticCurveTo(61.8, 55.2, 56.2, 56.0);
            ctx.lineTo(7.8, 56.0);
            ctx.quadraticCurveTo(2.2, 55.2, 4.4, 50.0);
            ctx.lineTo(26.4, 8.6);
            ctx.quadraticCurveTo(28.4, 5.0, 32.0, 5.0);
            ctx.closePath();
            ctx.fill();
            // Inner gold triangle
            var g = ctx.createLinearGradient(0, 9, 0, 54);
            g.addColorStop(0.0, "#ffdc2e");
            g.addColorStop(1.0, "#e2a700");
            ctx.fillStyle = g;
            ctx.beginPath();
            ctx.moveTo(32.0, 9.0);
            ctx.quadraticCurveTo(34.4, 9.0, 35.8, 11.6);
            ctx.lineTo(55.6, 49.0);
            ctx.quadraticCurveTo(56.8, 52.2, 53.2, 52.6);
            ctx.lineTo(10.8, 52.6);
            ctx.quadraticCurveTo(7.2, 52.2, 8.4, 49.0);
            ctx.lineTo(28.2, 11.6);
            ctx.quadraticCurveTo(29.6, 9.0, 32.0, 9.0);
            ctx.closePath();
            ctx.fill();
            // White exclamation mark
            ctx.fillStyle = "#ffffff";
            ctx.beginPath();
            ctx.roundedRect(29.4, 21.0, 5.2, 18.0, 2.6, 2.6);
            ctx.fill();
            ctx.beginPath();
            ctx.arc(32.0, 44.5, 3.0, 0, Math.PI * 2);
            ctx.fill();
            // Overlapping sky-blue cloud badge at bottom-right (32, 32, 32x32)
            var cg = ctx.createLinearGradient(32, 37, 64, 60);
            cg.addColorStop(0.0, "#50c4ff");
            cg.addColorStop(1.0, "#1c80f6");
            ctx.fillStyle = cg;
            ctx.beginPath();
            ctx.moveTo(39.0, 58.0);
            ctx.lineTo(57.5, 58.0);
            ctx.bezierCurveTo(62.2, 58.0, 64.0, 54.0, 63.0, 50.2);
            ctx.bezierCurveTo(62.2, 47.0, 59.6, 45.4, 57.2, 45.5);
            ctx.bezierCurveTo(56.8, 40.2, 52.8, 37.0, 48.2, 37.0);
            ctx.bezierCurveTo(43.8, 37.0, 40.4, 40.0, 39.8, 44.2);
            ctx.bezierCurveTo(35.6, 44.4, 32.6, 47.6, 32.6, 51.5);
            ctx.bezierCurveTo(32.6, 55.2, 35.4, 58.0, 39.0, 58.0);
            ctx.closePath();
            ctx.fill();
        }
        Connections { target: root; function onDarkChanged() { syncWarnIcon.requestPaint(); } }
    }

    Text {
        x: 84; y: 16; width: 380; height: 16
        text: root.headingText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 84; y: 40; width: 380; height: 14
        text: root.bodyText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    // Bordered alternating-row syncing apps table (84, 62, 380x207)
    Rectangle {
        x: 84; y: 62; width: 380; height: 207
        color: root.rowEven
        border.width: 1; border.color: root.tblBorder
        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            Repeater {
                model: 6
                delegate: Rectangle {
                    required property int index
                    x: 0; y: index * 40; width: parent.width; height: 40
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    Rectangle {
        x: 306.5; y: 288; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 384.5; y: 288; width: 78.5; height: 24; radius: 6
        color: conMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Continue"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: conMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
