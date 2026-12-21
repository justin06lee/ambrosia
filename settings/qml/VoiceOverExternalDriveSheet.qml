import QtQuick
import Ambrosia

// VoiceOver Portable Preferences External Drive selector sheet, pixel-matched to macOS 27.3
// VoiceOver Utility GeneralView.nib (316×273 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 316
    implicitHeight: 273
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 19; y: 14; width: 200; height: 16
        text: "Select an external drive:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Striped drive list (20,38 276×184, 19pt rows)
    Rectangle {
        x: 20; y: 38; width: 276; height: 184
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        Item {
            x: 1; y: 1; width: 274; height: 182; clip: true
            Column {
                width: 274
                Repeater {
                    model: 10
                    Rectangle { width: 274; height: 19; color: index % 2 === 0 ? root.rowEven : root.rowOdd }
                }
            }
        }
    }

    Rectangle {
        x: 153; y: 230; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 230; y: 230; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
