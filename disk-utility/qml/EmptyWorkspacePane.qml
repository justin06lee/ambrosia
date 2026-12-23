import QtQuick
import Ambrosia

// Disk Utility empty/loading workspace pane, pixel-matched to macOS 27.3
// Disk Utility.app's SUEmptyWorkspaceViewController.nib (632×381 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string statusText: "Loading disks"
    property bool loading: true

    implicitWidth: 632
    implicitHeight: 381
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color spinInk: dark ? "#666666" : "#a8a8a8"

    // 16×16 8-spoke spinner (308, 182.5)
    Canvas {
        visible: root.loading
        x: Math.round((parent.width - 16) / 2)
        y: Math.round((parent.height - 16) / 2)
        width: 16
        height: 16
        property color ink: root.spinInk
        onInkChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            ctx.translate(8, 8);
            ctx.lineCap = "round";
            ctx.lineWidth = 1.6;
            for (let i = 0; i < 8; i++) {
                ctx.save();
                ctx.rotate(i * Math.PI / 4);
                ctx.globalAlpha = 0.25 + 0.75 * (i / 7.0);
                ctx.strokeStyle = ink;
                ctx.beginPath();
                ctx.moveTo(0, -3.5);
                ctx.lineTo(0, -6.8);
                ctx.stroke();
                ctx.restore();
            }
        }
    }

    // "Loading disks" 13pt centered below spinner (272.5, 206.5, 87×16)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((parent.height - 16) / 2) + 24
        height: 16
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
