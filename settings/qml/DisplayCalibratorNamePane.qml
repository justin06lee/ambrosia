// DisplayCalibratorNamePane.qml — macOS 27.3 Display Calibrator Assistant profile name pane
// Nib: Display Calibrator.app/NamePane-view-420x333 (420x333)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 420
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property alias profileName: nameInput.text
    property string noteText: ""

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Text {
        x: 20; y: 20; width: 380; height: 14
        text: "Give your profile a name."
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 31; y: 53; width: 300; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 32; y: 86; width: 368; height: 14
        visible: root.noteText.length > 0
        text: root.noteText
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 18; y: 299; width: 382; height: 14
        text: "After you have done this step, click the Continue button."
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
