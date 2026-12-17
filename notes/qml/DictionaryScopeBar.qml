import QtQuick
import Ambrosia

// Dictionary.app scope filter bar (ScopeBarView, 503x26).
// Pixel-matched against macOS 26 Dictionary.app (ScopeBarView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 503
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool allSelected: true

    signal allClicked()
    signal overflowClicked()

    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color pillFill: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color pillText: dark ? "#e1e1e1" : "#212121"
    readonly property color chevColor: dark ? "#dddddd" : "#252525"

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
            text: "All"
            font.family: Theme.uiFont
            font.pixelSize: 11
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
            ctx.reset();
            ctx.strokeStyle = root.chevColor;
            ctx.lineWidth = 1.2;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(3.2, 2.3); ctx.lineTo(8.0, 7.2); ctx.lineTo(3.2, 12.1);
            ctx.moveTo(8.8, 2.3); ctx.lineTo(13.6, 7.2); ctx.lineTo(8.8, 12.1);
            ctx.stroke();
        }
        Connections {
            target: root
            function onDarkChanged() { overflowChev.requestPaint(); }
        }
        MouseArea { anchors.fill: parent; onClicked: root.overflowClicked() }
    }
}
