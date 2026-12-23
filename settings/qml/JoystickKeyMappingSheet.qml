// JoystickKeyMappingSheet.qml — macOS 27.3 Golden Gate Game Controller Joystick D-pad Mapping sheet
// Nib: UIKitMacHelper.framework/UINSGameModuleJoystickConfig-view-318x150 (318x150)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 318
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool mappingEnabled: true
    property string upKey: ""
    property string leftKey: ""
    property string rightKey: ""
    property string downKey: ""
    property real deadzone: 0.4
    property string deadzoneText: String(Math.round(deadzone * 250))
    signal deleteClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color trackFill: dark ? "#393838" : "#e6e6e6"
    readonly property color trackActive: dark ? "#565454" : "#c5c5c5"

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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { joyChk.requestPaint() } }
        }
    }
    Text {
        x: 147; y: 20; height: 16
        text: "enabled"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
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

    // Slider track sits behind the lower D-pad box border; thumb sits in front (matches macOS 27.3 nib z-order)
    Rectangle {
        x: 90; y: 115; width: 137; height: 6; radius: 3
        color: root.trackFill
    }
    Rectangle {
        x: 90; y: 115
        width: Math.max(0, Math.min(137, (joyThumb.x + 10) - 90))
        height: 6; radius: 3
        color: root.trackActive
    }

    KeyCaptureField { x: 138; y: 43; text: root.upKey; onTextChanged: root.upKey = text }
    KeyCaptureField { x: 90;  y: 67; text: root.leftKey; onTextChanged: root.leftKey = text }
    KeyCaptureField { x: 186; y: 67; text: root.rightKey; onTextChanged: root.rightKey = text }
    KeyCaptureField { x: 138; y: 91; text: root.downKey; onTextChanged: root.downKey = text }

    // Slider thumb (20x16 pill)
    Rectangle {
        id: joyThumb
        x: 90 + Math.round(root.deadzone * 117)
        y: 110; width: 20; height: 16; radius: 8
        color: "#ffffff"
        border.width: root.dark ? 0 : 0.5
        border.color: "#d4d4d4"
    }
    MouseArea {
        x: 90; y: 108; width: 137; height: 22
        function setVal(mx) { root.deadzone = Math.max(0, Math.min(1, (mx - 10) / 117)) }
        onPressed: function(m) { setVal(m.x) }
        onPositionChanged: function(m) { if (pressed) setVal(m.x) }
    }

    // Numeric value readout below slider ("100")
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 129
        text: root.deadzoneText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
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
