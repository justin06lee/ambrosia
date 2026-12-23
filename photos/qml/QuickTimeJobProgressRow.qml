import QtQuick
import Ambrosia

// QuickTime Player export job progress row, pixel-matched to macOS 27.3
// QuickTime Player.app's MGJobProgressCollectionViewItem.nib (401×61 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property string titleText: "<<Do not localize>>"
    property string detailText: "<<Do not localize>>"
    property real progress: 0.0
    signal revealClicked()

    implicitWidth: 401
    implicitHeight: 61
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color titleInk: dark ? "#fbfbfb" : "#242424"
    readonly property color detailInk: dark ? "#a8a8a8" : "#5c5c5c"
    readonly property color progRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color progTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color progFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : "#aaaaaa"

    // Original Ambrosia 32×32 silver desktop enclosure glyph (14, 12)
    Canvas {
        x: 14; y: 12; width: 32; height: 32
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            const g = c.createLinearGradient(0, 10, 0, 26);
            g.addColorStop(0, "#ededed");
            g.addColorStop(1, "#a6a6a6");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(3, 11, 26, 13, 3, 3); c.fill();
            c.fillStyle = "#303030";
            c.fillRect(8, 20, 3, 1.5);
            c.fillRect(14, 20, 1.5, 1.5);
            c.fillStyle = "#5a5a5a";
            c.fillRect(6, 24, 20, 1.5);
        }
    }

    // 11pt job title (60, 7, 296×14)
    Text {
        x: 60; y: 7; width: 296; height: 14
        text: root.titleText
        color: root.titleInk
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Progress bar (60, 28, 295×6, r=3, nested 0.5pt rim)
    Rectangle {
        x: 60; y: 28; width: 295; height: 6; radius: 3
        color: root.progRim
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 2.5
            color: root.progTrack
        }
        Rectangle {
            x: 0; y: 0
            width: Math.max(3, Math.round(295 * Math.max(0, Math.min(1, root.progress))))
            height: 6; radius: 3
            color: root.progFill
        }
    }

    // 11pt detail text (60, 39, 294×13)
    Text {
        x: 60; y: 39; width: 294; height: 13
        text: root.detailText
        color: root.detailInk
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Reveal-in-Finder circular magnifier button (370, 23, 16×16)
    Canvas {
        x: 370; y: 23; width: 16; height: 16
        property bool dark: root.dark
        onDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.fillStyle = dark ? "#d8d8d8" : "#444444";
            c.beginPath(); c.arc(8, 8, 5.5, 0, Math.PI * 2); c.fill();
            c.strokeStyle = dark ? "#242222" : "#ffffff";
            c.lineWidth = 1.2;
            c.beginPath(); c.arc(7.3, 7.3, 2.1, 0, Math.PI * 2); c.stroke();
            c.beginPath(); c.moveTo(8.9, 8.9); c.lineTo(10.8, 10.8); c.stroke();
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.revealClicked() }
    }
}
