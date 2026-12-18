// JoystickKeyMappingSheet.qml — macOS 26 Game Controller Joystick D-pad Mapping sheet
// Nib: UIKitMacHelper.framework/UINSGameModuleJoystickConfig-view-318x150 (318x150)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 318
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool mappingEnabled: false
    property string upKey: ""
    property string leftKey: ""
    property string rightKey: ""
    property string downKey: ""
    property real deadzone: 0.0
    signal deleteClicked()
    signal saveClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color trackFill: Theme.dark ? "#343434" : "#dedede"

    // Enabled checkbox
    Rectangle {
        x: 124; y: 20; width: 16; height: 16; radius: 4.5
        color: root.mappingEnabled ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: joyChk
            anchors.fill: parent
            visible: root.mappingEnabled
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { joyChk.requestPaint() } }
        }
    }
    Text {
        x: 147; y: 20; height: 16
        text: "enabled"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 122; y: 18; width: 85; height: 20
        onClicked: { root.mappingEnabled = !root.mappingEnabled; joyChk.requestPaint() }
    }

    // 4 D-pad key capture fields
    component KeyCaptureField: Rectangle {
        property alias text: input.text
        width: 42; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            id: input
            anchors.fill: parent; anchors.margins: 4
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    KeyCaptureField { x: 138; y: 43; text: root.upKey; onTextChanged: root.upKey = text }
    KeyCaptureField { x: 90;  y: 67; text: root.leftKey; onTextChanged: root.leftKey = text }
    KeyCaptureField { x: 186; y: 67; text: root.rightKey; onTextChanged: root.rightKey = text }
    KeyCaptureField { x: 138; y: 91; text: root.downKey; onTextChanged: root.downKey = text }

    // Slider track over bottom edge of lower D-pad box (matches macOS 26 nib z-order)
    Rectangle {
        x: 90; y: 115; width: 137; height: 6; radius: 3
        color: root.trackFill
    }

    // Slider thumb (20x16 pill)
    Rectangle {
        x: 91 + Math.round(root.deadzone * 117)
        y: 110; width: 20; height: 16; radius: 8
        color: "#ffffff"
    }
    MouseArea {
        x: 90; y: 108; width: 137; height: 22
        function setVal(mx) { root.deadzone = Math.max(0, Math.min(1, (mx - 10) / 117)) }
        onPressed: function(m) { setVal(m.x) }
        onPositionChanged: function(m) { if (pressed) setVal(m.x) }
    }

    // Delete button
    Rectangle {
        x: 20; y: 106; width: 63.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Delete"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.deleteClicked() }
    }

    // Save button
    Rectangle {
        x: 244.5; y: 106; width: 53.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked() }
    }
}
