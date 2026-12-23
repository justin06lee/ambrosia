import QtQuick
import Ambrosia

// ColorSync Utility ICC Multi-Localized Unicode Tag inspector pane (MlucTag, 390x207).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app (MlucTag.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 390
    implicitHeight: 207
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var entries: []
    property int selectedIndex: -1

    signal addClicked()
    signal removeClicked(int index)

    readonly property color labelText: dark ? "#ffffff" : "#272727"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSub: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color sqBorder: dark ? "#5b5959" : "#afafaf"
    readonly property color sqGlyph: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        x: 20; y: 20; width: 355; height: 150
        color: root.tblBorder

        Rectangle {
            x: 1; y: 1; width: 353; height: 148
            color: root.tblFill
            clip: true

            // Header bar (27pt high: y=21..48, bottom border at y=48)
            Item {
                x: 0; y: 0; width: parent.width; height: 28

                Text { x: 15; y: 7; text: "Language"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: root.labelText }
                Rectangle { x: 77; y: 6; width: 1; height: 16; color: root.hdrDiv }
                Text { x: 95; y: 7; text: "Region"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: root.labelText }
                Rectangle { x: 150; y: 6; width: 1; height: 16; color: root.hdrDiv }
                Text { x: 156; y: 7; text: "String"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: root.labelText }

                Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
                Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.hdrSub }
            }

            ListView {
                x: 0; y: 28; width: parent.width; height: parent.height - 28
                model: root.entries
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: 353; height: 20
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                    Text { x: 15; anchors.verticalCenter: parent.verticalCenter; text: modelData.language || ""; font.family: Theme.uiFont; font.pixelSize: 12; color: root.selectedIndex === index ? "#ffffff" : root.labelText }
                    Text { x: 95; anchors.verticalCenter: parent.verticalCenter; text: modelData.region || ""; font.family: Theme.uiFont; font.pixelSize: 12; color: root.selectedIndex === index ? "#ffffff" : root.labelText }
                    Text { x: 156; anchors.verticalCenter: parent.verticalCenter; text: modelData.value || ""; font.family: Theme.uiFont; font.pixelSize: 12; color: root.selectedIndex === index ? "#ffffff" : root.labelText }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    // SmallSquare + button (20, 178, 20x21)
    Rectangle {
        x: 20; y: 178; width: 20; height: 21
        border.width: 1; border.color: root.sqBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.dark ? "#3b3939" : "#e5e5e5" }
            GradientStop { position: 0.33; color: root.dark ? "#3e3c3c" : "#ececec" }
            GradientStop { position: 0.67; color: root.dark ? "#413f3f" : "#f3f3f3" }
            GradientStop { position: 1.0; color: root.dark ? "#444242" : "#f7f7f7" }
        }
        Text { anchors.centerIn: parent; text: "+"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.sqGlyph }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked() }
    }

    // SmallSquare - button (40, 178, 20x21)
    Rectangle {
        x: 40; y: 178; width: 20; height: 21
        border.width: 1; border.color: root.sqBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.dark ? "#3b3939" : "#e5e5e5" }
            GradientStop { position: 0.33; color: root.dark ? "#3e3c3c" : "#ececec" }
            GradientStop { position: 0.67; color: root.dark ? "#413f3f" : "#f3f3f3" }
            GradientStop { position: 1.0; color: root.dark ? "#444242" : "#f7f7f7" }
        }
        Text { anchors.centerIn: parent; text: "-"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.sqGlyph }
        MouseArea { anchors.fill: parent; onClicked: root.removeClicked(root.selectedIndex) }
    }
}
