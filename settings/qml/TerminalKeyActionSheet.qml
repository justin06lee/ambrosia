import QtQuick
import Ambrosia

// Terminal Keyboard Action Editor sheet (TTAppPreferences-win-310x240, 310x270).
// Pixel-matched against macOS 27.3 Terminal.app (TTAppPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 310
    implicitHeight: 270
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int keyIndex: 0
    property int modifierIndex: 0
    property int actionIndex: 0
    property string sequenceText: ""

    signal deleteOneChar()
    signal canceled()
    signal accepted()

    readonly property var keyOptions: ["keys", "F1", "F2", "Forward Delete", "Home", "End", "Page Up", "Page Down"]
    readonly property var modifierOptions: ["modifiers", "None", "Shift", "Control", "Option"]
    readonly property var actionOptions: ["Send Text:", "Scroll to Top", "Scroll to Bottom", "Scroll Page Up", "Scroll Page Down"]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#fafafa" : "#060606"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component SmallPopUp: Rectangle {
        id: sp
        property string text: ""
        signal cycled()
        x: 76; width: 214; height: 20; radius: 5; color: root.popFill
        Text {
            x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter
            text: sp.text; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: spChev
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.5, 4.5); ctx.lineTo(5.0, 2.0); ctx.lineTo(7.5, 4.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(2.5, 7.5); ctx.lineTo(5.0, 10.0); ctx.lineTo(7.5, 7.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: sp.cycled() }
    }

    Text { x: 18; y: 22; width: 50; horizontalAlignment: Text.AlignRight; text: "Key:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp { y: 16; text: root.keyOptions[root.keyIndex]; onCycled: root.keyIndex = (root.keyIndex + 1) % root.keyOptions.length }

    Text { x: 18; y: 49; width: 50; horizontalAlignment: Text.AlignRight; text: "Modifier:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp { y: 45; text: root.modifierOptions[root.modifierIndex]; onCycled: root.modifierIndex = (root.modifierIndex + 1) % root.modifierOptions.length }

    Text { x: 18; y: 77; width: 50; horizontalAlignment: Text.AlignRight; text: "Action:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp { y: 74; text: root.actionOptions[root.actionIndex]; onCycled: root.actionIndex = (root.actionIndex + 1) % root.actionOptions.length }

    Rectangle {
        x: 75; y: 101; width: 216; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.sequenceText; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.sequenceText = text
        }
    }

    Rectangle {
        x: 178.5; y: 134; width: 111.5; height: 16; radius: 4; color: root.popFill
        Text { anchors.centerIn: parent; text: "Delete One Character"; font.family: Theme.uiFont; font.pixelSize: 10; color: root.popText }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.sequenceText.length > 0) root.sequenceText = root.sequenceText.slice(0, -1);
                root.deleteOneChar();
            }
        }
    }

    Text {
        x: 76; y: 158; width: 214
        wrapMode: Text.WordWrap
        text: "Control characters appear as a backslash followed by three octal digits. A backslash will appear as double backslashes."
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 170; y: 230; width: 56; height: 20; radius: 5; color: root.popFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText }
        MouseArea { anchors.fill: parent; onClicked: root.canceled() }
    }

    Rectangle {
        x: 234; y: 230; width: 56; height: 20; radius: 5; color: root.popFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText }
        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
