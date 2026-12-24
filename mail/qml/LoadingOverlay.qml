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
    readonly property color labelInk: "#929292"

    implicitWidth: 148
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: ground

    // 16×16 spinner (20, 24) with macOS 27.3 graduated 8-spoke alpha ramp
    Canvas {
        x: 20
        y: 24
        width: 16
        height: 16
        property bool isDark: overlay.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.lineWidth = 2.0;
            c.lineCap = "round";
            const lightCols = ["#868686", "#f0f0f0", "#dfdfdf", "#cdcdcd", "#bdbdbd", "#ababab", "#9a9a9a", "#8e8e8e"];
            const darkCols  = ["#a8a8a8", "#353333", "#464444", "#585656", "#6a6868", "#7c7b7b", "#8e8d8d", "#9d9c9c"];
            const cols = isDark ? darkCols : lightCols;
            for (let i = 0; i < 8; i++) {
                const a = (i * Math.PI) / 4 - Math.PI / 2;
                c.strokeStyle = cols[i];
                c.beginPath();
                c.moveTo(8 + Math.cos(a) * 3.8, 8 + Math.sin(a) * 3.8);
                c.lineTo(8 + Math.cos(a) * 6.9, 8 + Math.sin(a) * 6.9);
                c.stroke();
            }
        }
    }

    // 20pt "Loading..." text (44, 19.5, 96×24)
    Text {
        x: 44
        y: 19.5
        width: 96
        height: 24
        text: overlay.matchNib ? "Loading..." : overlay.labelText
        color: overlay.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        font.variableAxes: ({ "opsz": 20 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }
}
