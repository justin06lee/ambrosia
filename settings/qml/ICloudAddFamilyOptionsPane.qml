import QtQuick
import Ambrosia

// iCloud Family Sharing Add Family Member options pane (iCloudAddFamilyMember-view-447x139, 474x145).
// Pixel-matched against macOS 27.3 AOSUI.framework (iCloudAddFamilyMember.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 474
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int mode: 0 // 0 invite existing, 1 create child account
    property string recipient: ""

    readonly property color labelText: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlText: dark ? "#e3e2e2" : "#212121"
    readonly property color radOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radDot: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component SmallRadio: Item {
        id: sr
        property bool selected: false
        property string label: ""
        signal chosen()
        height: 16; width: 425
        Rectangle {
            x: 0; y: 2; width: 14; height: 14; radius: 7
            color: sr.selected ? root.radOnFill : root.radOffFill
            Rectangle {
                visible: sr.selected
                anchors.centerIn: parent; width: 5; height: 5; radius: 2.5
                color: root.radDot
            }
        }
        Text {
            x: 20; anchors.verticalCenter: parent.verticalCenter
            text: sr.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: sr.chosen() }
    }

    Text {
        x: 20; y: 20
        text: "Add a family member"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    SmallRadio {
        x: 20; y: 47
        label: "Enter a family member\u2019s name or email address."
        selected: root.mode === 0
        onChosen: root.mode = 0
    }

    Rectangle {
        x: 38; y: 70; width: 399.5; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.recipient
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.recipient = text
        }
    }

    SmallRadio {
        x: 20; y: 109
        label: "Create an Apple Account for a child who doesn\u2019t have an account."
        selected: root.mode === 1
        onChosen: root.mode = 1
    }
}
