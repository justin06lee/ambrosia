// macOS 27.3 System Settings ▸ Accessibility ▸ Spoken Content ▸ Edit Phrase List sheet.
// Pixel-matched against macOS 27.3 AccessibilitySettingsExtension SpeechPhraseListWindow (321×280 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 321
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var phrases: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested(int index)
    signal canceled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color listBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedFill: dark ? "#4c4b4b" : "#dedede"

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
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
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
        color: actMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: actMa
            anchors.fill: parent
            onClicked: parent.triggered()
        }
    }

    ActionBtn { y: 20; label: "Add"; onTriggered: root.addRequested() }
    ActionBtn { y: 55; label: "Remove"; onTriggered: root.removeRequested(root.selectedIndex) }
    ActionBtn { y: 202; label: "Cancel"; onTriggered: root.canceled() }
    ActionBtn { y: 237; label: "OK"; onTriggered: root.accepted() }
}
