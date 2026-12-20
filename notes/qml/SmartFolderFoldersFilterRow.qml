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
    color: Theme.dark ? "#242222" : "#ffffff"
    clip: true

    property string modeLabel: "Include"
    property alias text: input.text

    signal modeClicked()
    signal accepted(string folders)

    readonly property color popFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color inputInk: Theme.dark ? "#fbfbfb" : "#050505"

    Rectangle {
        x: 0; y: 0; width: 95; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 10; width: parent.width - 30; height: parent.height
            text: root.modeLabel
            color: root.popInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d");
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

    // Folder token field (x=-1, y=45, w=width+2, h=26, r=6 — side/bottom rims clipped at view edges)
    Rectangle {
        x: -1; y: 45; width: root.width + 2; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.inputInk; font.family: Theme.uiFont; font.pixelSize: 13
            selectByMouse: true; clip: true
            onAccepted: root.accepted(text)
        }
    }
}
