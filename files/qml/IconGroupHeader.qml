import QtQuick
import Ambrosia

// Grouped Icon View section header, pixel-matched to macOS 27.3 Finder's
// IconCollectionGroupHeaderView.nib (480×32 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string title: "Group Title"
    property bool expanded: true
    property bool showToggle: true
    property bool showFolderGlyph: true

    signal toggleClicked()

    readonly property color ink: dark ? "#d9d8d8" : "#383838"

    // 12×11 pt mini Finder blue folder glyph (x=19, y=10.5)
    Canvas {
        id: folderIcon
        x: 19; y: 10.5; width: 12; height: 11
        visible: root.showFolderGlyph
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            // Back tab
            ctx.fillStyle = "#56bce9";
            ctx.beginPath();
            ctx.roundedRect(0.2, 0.5, 5.2, 3.0, 1.0, 1.0);
            ctx.fill();
            // Upper folder body behind lip
            ctx.fillStyle = "#5ec8fa";
            ctx.beginPath();
            ctx.roundedRect(0.2, 1.6, 11.6, 3.2, 1.2, 1.2);
            ctx.fill();
            // Front folder face gradient
            var grad = ctx.createLinearGradient(0, 3.0, 0, 10.2);
            grad.addColorStop(0.0, "#76d6fc");
            grad.addColorStop(0.18, "#6ac8f2");
            grad.addColorStop(0.65, "#59bdeb");
            grad.addColorStop(1.0, "#46a8d6");
            ctx.fillStyle = grad;
            ctx.beginPath();
            ctx.roundedRect(0.2, 3.0, 11.6, 7.2, 1.4, 1.4);
            ctx.fill();
            // Subtle top specular lip
            ctx.fillStyle = "#87e5ff";
            ctx.fillRect(0.8, 3.2, 10.4, 0.7);
        }
    }

    Text {
        id: titleLabel
        x: root.showFolderGlyph ? 36.5 : 19
        y: 6.5
        height: 19
        text: root.title
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 15 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        id: toggleLabel
        x: Math.max(titleLabel.x + titleLabel.implicitWidth + 10, root.width - 74.5)
        y: 8
        height: 16
        visible: root.showToggle
        text: root.expanded ? "Show Less" : "Show More"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleClicked()
        }
    }
}
