import QtQuick
import Ambrosia

// Notes Smart Folder Shared/Participants filter row (owner pop-up + match pop-up +
// participants token field), pixel-matched to macOS 26 Notes'
// SmartFolderParticipantsFilterView.nib (478×74 pt).
Rectangle {
    id: root

    implicitWidth: 478
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"
    clip: true

    property string ownerLabel: "Me"
    property string matchLabel: "All Selected"
    property alias text: input.text

    signal ownerClicked()
    signal matchClicked()
    signal accepted(string people)

    readonly property color popFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color popInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color inputInk: Theme.dark ? "#fafafa" : "#060606"

    component PartPopup: Rectangle {
        property string label: ""
        signal clicked()
        y: 0; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 10; width: parent.width - 30; height: parent.height
            text: parent.label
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

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    PartPopup { x: 0; width: 141.5; label: root.ownerLabel; onClicked: root.ownerClicked() }
    PartPopup { x: 149.5; width: 127.5; label: root.matchLabel; onClicked: root.matchClicked() }

    // Participants token field (x=-1, y=49, w=width+2, h=26, r=6)
    Rectangle {
        x: -1; y: 49; width: root.width + 2; height: 26; radius: 6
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
