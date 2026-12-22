import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app MigrationEntryView.nib (480x172)
// Migration Assistant transfer mode selector with four radio options.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string intentionLabel: "Intention Label"
    property var options: ["Option 0", "Option 1", "Option 2", "Option 3"]
    property int selectedIndex: 0

    signal selectionChanged(int index)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color radioText: dark ? "#e3e3e3" : "#343434"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 191
        y: 40
        width: 98
        height: 16
        text: root.intentionLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Repeater {
        model: root.options
        delegate: Item {
            required property int index
            required property string modelData
            x: 193
            y: 64 + index * 24
            width: 240
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedIndex === index ? root.radioOn : root.radioOff

                Rectangle {
                    visible: root.selectedIndex === index
                    anchors.centerIn: parent
                    width: 5.5
                    height: 5.5
                    radius: 2.75
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: modelData
                color: root.radioText
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.selectedIndex = index
                    root.selectionChanged(index)
                }
            }
        }
    }
}
