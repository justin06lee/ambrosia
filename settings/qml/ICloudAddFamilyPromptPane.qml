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

    readonly property color labelText: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlText: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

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
