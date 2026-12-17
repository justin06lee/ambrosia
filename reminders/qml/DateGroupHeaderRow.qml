import QtQuick
import Ambrosia

// Reminders collapsible date/section group header row, pixel-matched to
// macOS 26's TTRMRemindersListHeaderCellView.nib (473×58 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string title: "Mon Jun 8"
    property bool expanded: false

    signal toggled()

    width: 473
    height: 58
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 0
        y: 19
        width: parent.width - 28
        text: root.title
        color: root.dark ? "#e0e0e0" : "#222222"
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Canvas {
        x: parent.width - 18
        y: 22
        width: 10
        height: 14
        rotation: root.expanded ? 90 : 0
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = root.dark ? "#9a9a9a" : "#7b7b7b";
            ctx.lineWidth = 1.5;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(2.5, 2);
            ctx.lineTo(7.5, 7);
            ctx.lineTo(2.5, 12);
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
            root.expanded = !root.expanded;
            root.toggled();
        }
    }
}
