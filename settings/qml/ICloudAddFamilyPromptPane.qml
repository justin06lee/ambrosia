import QtQuick
import Ambrosia

// iCloud Family Sharing Add Family Member prompt (iCloudAddFamilyMember-view-337x111, 337x114).
// Pixel-matched against macOS 27.3 AOSUI.framework (iCloudAddFamilyMember.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 337
    implicitHeight: 114
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string recipient: ""

    readonly property color labelText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color ctrlText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 20; y: 24
        text: "Add a family member"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 20; y: 48
        text: "Enter a family member\u2019s name or email address."
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 19; y: 71; width: 299; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.recipient
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlText
            onTextEdited: root.recipient = text
        }
    }
}
