import QtQuick
import Ambrosia

// Print Dialog Show Presets sheet (PMShowPresetsWindow, 398x393).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PMShowPresetsWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 398
    implicitHeight: 393
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var presets: []
    property int selectedIndex: -1
    property bool resetAfterPrinting: false

    signal removeClicked(int selectedIndex)
    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color tableBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20; y: 20; width: 100
        text: "Preset List:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 20; y: 44; width: 358; height: 217
        color: root.tableBase
        border.width: 1; border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 356; height: 215
            clip: true

            Repeater {
                model: 11
                Rectangle {
                    required property int index
                    x: 0; y: index * 21; width: 356; height: 21
                    color: (index % 2 === 1) ? root.tableAlt : root.tableBase
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.presets
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width; height: 21
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                    Text {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: String(modelData)
                        font.family: Theme.uiFont; font.pixelSize: 13
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    // Remove (-) rounded button (20, 269, 37.5x24)
    Rectangle {
        x: 20; y: 269; width: 37.5; height: 24; radius: 6; color: root.btnFill
        Rectangle { anchors.centerIn: parent; width: 10; height: 1; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.removeClicked(root.selectedIndex) }
    }

    Item {
        x: 20; y: 313; width: 355; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.resetAfterPrinting ? Theme.accent.bg : root.checkOffFill
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Reset Presets Menu to “Default Settings” After Printing"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.checkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.resetAfterPrinting = !root.resetAfterPrinting }
    }

    Rectangle {
        x: 234; y: 349; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 312; y: 349; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
