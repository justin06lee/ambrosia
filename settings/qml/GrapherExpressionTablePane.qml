import QtQuick
import Ambrosia

// Grapher Evaluator Expression / Value table pane (Evaluator-view-300x172, 300x172).
// Pixel-matched against macOS 27.3 Grapher.app (Evaluator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var rows: []
    property int selectedIndex: -1

    readonly property color labelText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color tblBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color tblEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrColBg: dark ? "#242424" : "#e9e9e9"
    readonly property color hdrDiv: dark ? "#494949" : "#cecece"
    readonly property color vGridEven: dark ? "#404040" : "#e9e9e9"
    readonly property color vGridOdd: dark ? "#4b4b4b" : "#dedfdf"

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
                Rectangle { x: 118; y: 0; width: 1; height: 27; color: root.hdrColBg }
                Rectangle { x: 118; y: 6; width: 1; height: 16; color: root.hdrDiv }
                Text { x: 124; y: 7; text: "Value"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: root.labelText }
                Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
                Rectangle { x: 118; y: 27; width: 1; height: 1; color: root.dark ? "#414141" : "#cecece" }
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
                        Rectangle {
                            x: 118; y: 0; width: 1; height: parent.height
                            color: (index % 2 === 0) ? root.vGridEven : root.vGridOdd
                        }
                    }
                }

                Rectangle { visible: root.dark; x: 0; y: 0; width: parent.width; height: 0.5; color: "#323232" }
                Rectangle { visible: root.dark; x: 118; y: 0; width: 1; height: 0.5; color: "#4f4f4f" }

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
