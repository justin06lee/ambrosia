import QtQuick
import Ambrosia

// Notes Smart Folder Folders filter row (Include/Exclude pop-up + folder token field),
// pixel-matched to macOS 27.3 Notes' SmartFolderFoldersFilterView.nib (480×70 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 70
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"
    clip: true

    property string modeLabel: "Include"
    property alias text: input.text

    signal modeClicked()
    signal accepted(string folders)

    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color inputInk: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        x: 0; y: 0; width: 95; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: parent.height
            text: root.modeLabel
            color: root.popInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4.5; width: 12; height: 15
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.popInk;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.modeClicked() }
    }

    // Folder token field (x=-1, y=45, w=width+2, h=26, r=6 — side/bottom rims clipped at view edges)
    Rectangle {
        x: -1; y: 45; width: root.width + 2; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.inputInk; renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 })
            selectByMouse: true; clip: true
            onAccepted: root.accepted(text)
        }
    }
}
