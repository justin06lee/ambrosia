import QtQuick
import Ambrosia

// VoiceOver Utility Speech Language Chooser sheet (Speech-LanguageChooserSheet, 360x440).
// Pixel-matched against macOS 27.3 VoiceOver Utility.app (Speech-LanguageChooserSheet.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 360
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var languages: []
    property int selectedIndex: -1

    signal cancelled()
    signal addRequested(int index)

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20
        y: 20
        text: "Choose a language to add:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Language list box (20, 44, 320x332)
    Rectangle {
        x: 20
        y: 44
        width: 320
        height: 332
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.languages
            delegate: Rectangle {
                width: 318
                height: 22
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"

                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Cancel (196, 396, 66x24)
    Rectangle {
        x: 196
        y: 396
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Add (274, 396, 66x24)
    Rectangle {
        x: 274
        y: 396
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addRequested(root.selectedIndex)
        }
    }
}
