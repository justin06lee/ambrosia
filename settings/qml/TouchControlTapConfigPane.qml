import QtQuick
import Ambrosia

// Touch Alternatives Tap control configuration pane (UINSGameModuleTapConfig, 306x164).
// Pixel-matched against macOS 26 UIKitMacHelper.framework (UINSGameModuleTapConfig.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 306
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool controlEnabled: false
    property string keyBinding: ""
    property var modifiers: ["None", "Left Shift", "Right Shift"]
    property int modifierIndex: 0

    signal deleteClicked()
    signal saveClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color ctrlText: dark ? "#dddddd" : "#262626"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color chkOffFill: dark ? "#343434" : "#dedede"
    readonly property color chkOnFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: dark ? "#e1e1e1" : "#202020"

    Item {
        x: 118; y: 20; width: 72; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.controlEnabled ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: tapChk
                anchors.fill: parent; visible: root.controlEnabled
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "enabled"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.controlEnabled = !root.controlEnabled }
    }

    Text { x: 72; y: 48; width: 29; text: "key:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 104; y: 43; width: 98; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.keyBinding; onTextChanged: root.keyBinding = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Text { x: 43; y: 92; width: 58; text: "Modifier:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 105; y: 88; width: 111; height: 24; radius: 6; color: root.btnFill
        Text {
            x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter
            text: root.modifiers[root.modifierIndex] || "None"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight
        }
        Canvas {
            id: modChev
            x: parent.width - 19; y: 5; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.btnText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(4, 5.5); ctx.lineTo(7, 2.5); ctx.lineTo(10, 5.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(4, 8.5); ctx.lineTo(7, 11.5); ctx.lineTo(10, 8.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.modifierIndex = (root.modifierIndex + 1) % root.modifiers.length }
    }

    Rectangle {
        x: 20; y: 120; width: 63.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Delete"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.deleteClicked() }
    }

    Rectangle {
        x: 232.5; y: 120; width: 53.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Save"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked() }
    }
}
