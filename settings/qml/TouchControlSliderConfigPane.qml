import QtQuick
import Ambrosia

// Touch Alternatives Slider control configuration pane (UINSGameModuleSliderConfig, 306x164).
// Pixel-matched against macOS 27.3 UIKitMacHelper.framework (UINSGameModuleSliderConfig.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 306
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool controlEnabled: true
    property string increaseKey: ""
    property string decreaseKey: ""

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
                id: slChk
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
