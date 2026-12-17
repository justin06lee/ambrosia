import QtQuick
import Ambrosia

// Print Dialog Select Presets sheet (PMSelectPresets, 422x459).
// Pixel-matched against macOS 26 PrintingPrivate.framework (PMSelectPresets.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 422
    implicitHeight: 459
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var presets: []
    property int selectedIndex: -1
    property string statusText: "No Presets Applied"

    signal cancelClicked()
    signal okClicked(int index)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblOdd: dark ? "#292929" : "#f4f5f5"

    Text {
        x: 20; y: 20; width: 130
        text: " Presets to Apply:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 20; y: 44; width: 382; height: 319
        color: root.tblBorder

        Item {
            x: 1; y: 1; width: 380; height: 317
            clip: true

            Repeater {
                model: 16
                Rectangle {
                    x: 0; y: index * 21; width: 380; height: 21
                    color: (index % 2 === 0) ? root.tblEven : root.tblOdd
                }
            }

            ListView {
                anchors.fill: parent
                model: root.presets
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: 380; height: 21
                    color: root.selectedIndex === index
                           ? (root.dark ? "#1b59b5" : "#0063e1")
                           : "transparent"
                    Text {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: typeof modelData === "string" ? modelData : (modelData.name || "")
                        font.family: Theme.uiFont; font.pixelSize: 13
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    Text {
        x: 20; y: 371; width: 386
        text: "The most recent selection may override previously selected presets."
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText
    }

    Text {
        x: 20; y: 393; width: 386
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelText
    }

    Rectangle {
        x: 258; y: 415; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 336; y: 415; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked(root.selectedIndex) }
    }
}
