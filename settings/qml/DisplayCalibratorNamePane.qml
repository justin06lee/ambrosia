// DisplayCalibratorNamePane.qml — macOS 26 Display Calibrator Assistant profile name pane
// Nib: Display Calibrator.app/NamePane-view-420x333 (420x336)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 336
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias profileName: nameInput.text
    property string noteText: ""

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 20; y: 20; width: 380; height: 14
        text: "Give your profile a name."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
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
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
        }
    }

    Text {
        x: 32; y: 86; width: 368; height: 14
        visible: root.noteText.length > 0
        text: root.noteText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 302; width: 382; height: 14
        text: "After you have done this step, click the Continue button."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
