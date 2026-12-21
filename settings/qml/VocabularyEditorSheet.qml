// VocabularyEditorSheet.qml — macOS 27.3 Accessibility Voice Control Add Vocabulary Entry sheet
// Nib: AccessibilitySettingsExtension.appex/VocabularyEditorWindow (300x168)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 168
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property alias phrase: phraseInput.text
    signal cancelClicked()
    signal saveClicked(string phrase)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 20; y: 20; width: 260; height: 16
        text: "Add Vocabulary Entry"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 44; width: 260
        text: "Type a word or phrase as you'd like it entered when recognized."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    Rectangle {
        x: 19; y: 79; width: 262; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1

        TextInput {
            id: phraseInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
            onAccepted: root.saveClicked(text)
        }
    }

    Rectangle {
        x: 136; y: 124; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 214; y: 124; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked(root.phrase) }
    }
}
