// macOS 26 Audio MIDI Setup ▸ Edit Configurations sheet.
// Pixel-matched against macOS 26 MIDIPanel-win-392x203 (392×203 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 392
    implicitHeight: 203
    width: implicitWidth
    height: implicitHeight

    property var configurations: []
    property int selectedIndex: -1

    signal duplicateRequested(int index)
    signal renameRequested(int index)
    signal deleteRequested(int index)
    signal doneRequested()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color listBorder: dark ? "#353535" : "#dddddd"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20.5
        y: 20
        text: "Edit your configurations:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Configurations list box (x:20 y:45 w:249.5 h:138)
    Rectangle {
        x: 20
        y: 45
        width: 249.5
        height: 138
        color: root.listFill
        border.color: root.listBorder
        border.width: 1

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.configurations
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

    component MidiBtn: Rectangle {
        property string label: ""
        signal triggered()
        x: 290.5
        width: 81.5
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

    MidiBtn { y: 45; label: "Duplicate"; onTriggered: root.duplicateRequested(root.selectedIndex) }
    MidiBtn { y: 82; label: "Rename"; onTriggered: root.renameRequested(root.selectedIndex) }
    MidiBtn { y: 119; label: "Delete"; onTriggered: root.deleteRequested(root.selectedIndex) }
    MidiBtn { y: 159; label: "Done"; onTriggered: root.doneRequested() }
}
