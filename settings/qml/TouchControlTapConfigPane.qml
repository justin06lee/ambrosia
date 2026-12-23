import QtQuick
import Ambrosia

// Touch Alternatives Tap control configuration pane (UINSGameModuleTapConfig, 306x164).
// Pixel-matched against macOS 27.3 UIKitMacHelper.framework (UINSGameModuleTapConfig.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 306
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool controlEnabled: true
    property string keyBinding: "Space"
    property var modifiers: ["None", "Left Shift", "Right Shift"]
    property int modifierIndex: 0

    signal deleteClicked()
    signal saveClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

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
                    if (!ctx) return;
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
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.dark ? "#e1e1e1" : "#212121"; clip: true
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
                if (!ctx) return;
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
