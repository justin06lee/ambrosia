import QtQuick
import Ambrosia

// Markup Signature Description input sheet (AKSignatureDescriptionInputViewController, 388x124).
// Pixel-matched against macOS 27.3 Golden Gate AnnotationKit.framework (AKSignatureDescriptionInputViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 388
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string descriptionText: ""

    signal cancelClicked()
    signal doneClicked(string text)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 20; y: 20; width: 280
        text: "Enter a description for your signature here:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 19; y: 43; width: 350; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.descriptionText; onTextChanged: root.descriptionText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Rectangle {
        x: 234; y: 80; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 312; y: 80; width: 56; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked(root.descriptionText) }
    }
}
