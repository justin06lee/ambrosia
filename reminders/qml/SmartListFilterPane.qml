import QtQuick
import Ambrosia

// Reminders Custom Smart List filter editor pane, pixel-matched to macOS 26's
// TTRMListDetailFilterEditorViewController.storyboardc (450×138 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var matchModes: ["all", "any"]
    property int matchIndex: 0

    signal matchModeChanged(string mode)

    width: 450
    height: 138
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    Text {
        x: 0
        y: 12
        text: "Include reminders matching"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 176.5
        y: 8
        width: 69
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.matchModes[root.matchIndex] || "all"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#262626";
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2, 4.5);
                ctx.lineTo(5, 1.5);
                ctx.lineTo(8, 4.5);
                ctx.moveTo(2, 7.5);
                ctx.lineTo(5, 10.5);
                ctx.lineTo(8, 7.5);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.matchIndex = (root.matchIndex + 1) % root.matchModes.length;
                root.matchModeChanged(root.matchModes[root.matchIndex]);
            }
        }
    }

    Text {
        x: 253.5
        y: 12
        text: "of the following filters:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
}
