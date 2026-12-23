import QtQuick
import Ambrosia

// Message loading overlay, pixel-matched to macOS 27.3 Mail's
// LoadingOverlay.nib (148×64 pt).
Rectangle {
    id: overlay

    property bool dark: Theme.dark
    property bool matchNib: false
    property string labelText: "Loading…"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color spinnerInk: dark ? "#666666" : "#8e8e8e"
    readonly property color labelInk: "#929292"

    implicitWidth: 149
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: ground

    // 16×16 spinner (20, 24)
    Canvas {
        x: 20
        y: 24
        width: 16
        height: 16
        property color ink: overlay.spinnerInk
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.strokeStyle = ink;
            c.lineWidth = 1.5;
            c.lineCap = "round";
            for (let i = 0; i < 8; i++) {
                const a = (i * Math.PI) / 4;
                c.beginPath();
                c.moveTo(8 + Math.cos(a) * 3.5, 8 + Math.sin(a) * 3.5);
                c.lineTo(8 + Math.cos(a) * 6.8, 8 + Math.sin(a) * 6.8);
                c.stroke();
            }
        }
    }

    // 20pt "Loading…" text (44, 20, 89×24)
    Text {
        x: 44
        y: 20
        width: 89
        height: 24
        text: overlay.labelText
        color: overlay.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        verticalAlignment: Text.AlignVCenter
    }
}
