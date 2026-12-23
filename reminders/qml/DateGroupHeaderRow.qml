import QtQuick
import Ambrosia

// Reminders collapsible date/section group header row, pixel-matched to
// macOS 27.3's TTRMRemindersListHeaderCellView.nib (473×58 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string title: "Mon Jun 8"
    property bool expanded: false

    signal toggled()

    implicitWidth: 473
    implicitHeight: 58
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 0
        y: 19
        width: parent.width - 28
        text: root.title
        color: root.dark ? "#fbfbfb" : "#050505"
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
        property color ink: root.dark ? "#a8a8a8" : "#919191"
        onInkChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = ink;
            ctx.lineWidth = 1.5;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(2.5, 1.8);
            ctx.lineTo(8.0, 7.0);
            ctx.lineTo(2.5, 12.2);
            ctx.stroke();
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
