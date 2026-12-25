import QtQuick
import Ambrosia

// Dictionary.app scope filter bar (ScopeBarView, 503x26).
// Pixel-matched against macOS 27.3 Dictionary.app (ScopeBarView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 503
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool allSelected: true

    signal allClicked()
    signal overflowClicked()

    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color pillFill: dark ? "#474646" : "#e5e5e5"
    readonly property color pillText: dark ? "#e2e2e2" : "#222222"
    readonly property color chevColor: dark ? "#e0e0e0" : "#242424"

    // Top 0.5pt hairline from NSBox separator at y=-0.5, h=1.0
    Rectangle {
        x: 0
        y: 0
        width: 503
        height: 0.5
        color: root.sepColor
    }

    Rectangle {
        x: 8
        y: 3
        width: 34.5
        height: 20
        radius: 5
        color: root.allSelected ? root.pillFill : "transparent"

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "All"
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 12 })
            color: root.pillText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.allSelected = true;
                root.allClicked();
            }
        }
    }

    // Overflow double-chevron (>>) at (480.5..492.5, 7.5..19.0)
    Canvas {
        id: overflowChev
        x: 478
        y: 6
        width: 16
        height: 14
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            ctx.strokeStyle = root.chevColor;
            ctx.lineWidth = 1.2;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(3.2, 2.6); ctx.lineTo(8.0, 7.3); ctx.lineTo(3.2, 12.0);
            ctx.moveTo(8.8, 2.6); ctx.lineTo(13.6, 7.3); ctx.lineTo(8.8, 12.0);
            ctx.stroke();
        }
        Connections {
            target: root
            function onDarkChanged() { overflowChev.requestPaint(); }
        }
        MouseArea { anchors.fill: parent; onClicked: root.overflowClicked() }
    }
}
