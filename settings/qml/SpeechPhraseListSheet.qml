// macOS 26 System Settings ▸ Accessibility ▸ Spoken Content ▸ Edit Phrase List sheet.
// Pixel-matched against macOS 26 SpeechPhraseListWindow-win-321x280 (321×280 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 321
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight

    property var phrases: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested(int index)
    signal canceled()
    signal accepted()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color listBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Phrase list box (x:20 y:20 w:200.5 h:240)
    Rectangle {
        x: 20
        y: 20
        width: 200.5
        height: 240
        color: root.listFill
        border.color: root.listBorder
        border.width: 1

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.phrases
            delegate: Rectangle {
                required property string modelData
                required property int index
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex ? Theme.accent : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    component ActionBtn: Rectangle {
        property string label: ""
        signal triggered()
        x: 228.5
        width: 72.5
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.triggered()
        }
    }

    ActionBtn { y: 20; label: "Add"; onTriggered: root.addRequested() }
    ActionBtn { y: 55; label: "Remove"; onTriggered: root.removeRequested(root.selectedIndex) }
    ActionBtn { y: 202; label: "Cancel"; onTriggered: root.canceled() }
    ActionBtn { y: 237; label: "OK"; onTriggered: root.accepted() }
}
