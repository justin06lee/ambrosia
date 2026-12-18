// SpeechLanguageChooserSheet.qml — VoiceOver Speech language chooser sheet
// Nib: VoiceOver Utility.app/Speech-LanguageChooserSheet-win-360x440 (360x440)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 360
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var languages: []
    property int selectedIndex: -1

    signal cancelClicked()
    signal addClicked(int index)

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 20
        text: "Choose a language to add:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 20; y: 44; width: 320; height: 332
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
        ListView {
            anchors.fill: parent; anchors.margins: 1
            clip: true
            model: root.languages
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width; height: 22
                color: index === root.selectedIndex ? Theme.accent : "transparent"
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelText
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    Rectangle {
        x: 196; y: 396; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 274; y: 396; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked(root.selectedIndex) }
    }
}
