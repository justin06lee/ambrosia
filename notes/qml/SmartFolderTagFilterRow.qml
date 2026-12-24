import QtQuick
import Ambrosia

// Notes Smart Folder Tags filter row (mode pop-up + token field), pixel-matched to
// macOS 27.3 Notes' SmartFolderTagFilterView.nib (684×30 pt).
Rectangle {
    id: root

    implicitWidth: 684
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"
    clip: true

    property string modeLabel: "All Selected"
    property alias text: input.text

    signal modeClicked()
    signal accepted(string tags)

    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color inputInk: dark ? "#fbfbfb" : "#050505"

    // Mode pop-up button (x=0, y=0, w=178, h=24, r=6)
    Rectangle {
        x: 0; y: 0; width: 178; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 12; width: parent.width - 30; height: parent.height
            text: root.modeLabel
            color: root.popInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.popInk;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.2);
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.8);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.modeClicked() }
    }

    // Token input field (x=185, y=-1, w=499, h=25, r=6 — top border clipped at y=0 as nib)
    Rectangle {
        x: 185; y: -1; width: root.width - 185; height: 25; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.inputInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 })
            selectByMouse: true
            clip: true
            onAccepted: root.accepted(text)
        }
    }
}
