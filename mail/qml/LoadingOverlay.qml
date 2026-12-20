import QtQuick
import Ambrosia

// Message loading overlay, pixel-matched to macOS 27.3 Mail's
// LoadingOverlay.nib (148×64 pt).
Rectangle {
    id: overlay

    property bool matchNib: false
    property string labelText: "Loading…"

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color spinnerInk: Theme.dark ? "#666666" : "#8e8e8e"
    readonly property color labelInk: "#929292"

    width: 148
    height: 64
    color: ground

    // 16×16 spinner (20, 24)
    Canvas {
        x: 20
        y: 24
        width: 16
        height: 16
        property bool dark: Theme.dark
        onDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.strokeStyle = overlay.spinnerInk;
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
