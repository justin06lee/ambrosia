import QtQuick
import Ambrosia

// Grapher Evaluator Expression / Value table pane (Evaluator-view-300x172, 300x172).
// Pixel-matched against macOS 26 Grapher.app (Evaluator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var rows: []
    property int selectedIndex: -1

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color vGrid: dark ? Qt.rgba(1, 1, 1, 0.118) : Qt.rgba(0, 0, 0, 0.098)

    Rectangle {
        x: 20; y: 20; width: 260; height: 132
        color: root.tblBorder

        Item {
            x: 1; y: 1; width: 258; height: 130
            clip: true

            // Header bar (y=21..49)
            Rectangle {
                x: 0; y: 0; width: parent.width; height: 28
                color: root.tblEven
                Text { x: 10; y: 7; text: "Expression"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: root.labelText }
                Rectangle { x: 118; y: 6; width: 1; height: 16; color: root.hdrDiv }
                Text { x: 124; y: 7; text: "Value"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: root.labelText }
                Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
            }

            // Striped table body (y=49..151, pitch 19pt)
            Item {
                x: 0; y: 28; width: parent.width; height: parent.height - 28
                clip: true

                Repeater {
                    model: 6
                    Rectangle {
                        x: 0; y: index * 19; width: parent.width; height: 19
                        color: (index % 2 === 0) ? root.tblEven : root.tblOdd
                    }
                }

                Rectangle { visible: root.dark; x: 0; y: 0; width: parent.width; height: 0.5; color: "#2e2e2e" }
                Rectangle { x: 118; y: 0; width: 1; height: parent.height; color: root.vGrid }

                ListView {
                    anchors.fill: parent
                    model: root.rows
                    delegate: Rectangle {
                        required property int index
                        required property var modelData
                        width: 258; height: 19
                        color: root.selectedIndex === index ? (root.dark ? "#1b59b5" : "#0063e1") : "transparent"
                        Text { x: 10; width: 104; anchors.verticalCenter: parent.verticalCenter; text: modelData.expression || ""; font.family: Theme.uiFont; font.pixelSize: 12; color: root.selectedIndex === index ? "#ffffff" : root.labelText; elide: Text.ElideRight }
                        Text { x: 124; width: 128; anchors.verticalCenter: parent.verticalCenter; text: modelData.value || ""; font.family: Theme.uiFont; font.pixelSize: 12; color: root.selectedIndex === index ? "#ffffff" : root.labelText; elide: Text.ElideRight }
                        MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                    }
                }
            }
        }
    }
}
