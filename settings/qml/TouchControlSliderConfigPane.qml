import QtQuick
import Ambrosia

// Touch Alternatives Slider control configuration pane (UINSGameModuleSliderConfig, 306x164).
// Pixel-matched against macOS 26 UIKitMacHelper.framework (UINSGameModuleSliderConfig.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 306
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool controlEnabled: false
    property string increaseKey: ""
    property string decreaseKey: ""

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
                id: slChk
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

    Text { x: 88.5; y: 48; width: 85; text: "Increase Key:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 176.5; y: 43; width: 42; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.increaseKey; onTextChanged: root.increaseKey = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Text { x: 85.5; y: 80; width: 91; text: "Decrease Key:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 179.5; y: 75; width: 42; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.decreaseKey; onTextChanged: root.decreaseKey = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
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
